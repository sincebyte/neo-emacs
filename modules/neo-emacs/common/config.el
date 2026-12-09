(defun doom-dashboard-widget-footer () "For empty element." (insert ""))
(setq fancy-splash-image (concat doom-user-dir "images/logo.png"))
(set-default 'truncate-lines nil   )
(after! with-editor
  (setq with-editor-emacsclient-executable
        (or (with-editor-locate-emacsclient)
            "/opt/homebrew/opt/emacs-plus@31/bin/emacsclient")))

(global-set-key (kbd "<RET>" ) 'evil-ret )

;; 几乎不再用键盘宏：解绑默认的录制/重放键，避免误触进入录制状态
;; （`F3' 一按就开始录制，modeline 会一直显示录制中）。
;; 宏本身没有禁用，需要时仍可用 `M-x kmacro-*' 或 `C-x C-k' 前缀。
(dolist (key '("C-x (" "C-x )" "C-x e" "<f3>" "<f4>"))
  (global-unset-key (kbd key)))

;; evil normal state 的 `q' 同样是录制宏，一并去掉。
;; 不能只 unset：normal state 没绑定时会退到 global-map 的
;; `self-insert-command'，按 q 就变成插入字符。绑到 `ignore' 静默吞掉。
;; 执行宏的 `@' / `Q' 保留。
(after! evil
  (define-key evil-normal-state-map (kbd "q") #'ignore))

(setq enable-local-variables :safe
      byte-compile-warnings '(not free-vars unresolved callargs redefine obsolete noruntime cl-functions interactive-only make-local))

(prefer-coding-system 'utf-8-unix)
(set-default-coding-systems 'utf-8-unix)
(set-terminal-coding-system 'utf-8-unix)
(set-keyboard-coding-system 'utf-8-unix)
(setq file-coding-system-alist
      '(("\\.sql\\'" . utf-8)
        ("\\.txt\\'" . utf-8)
        ("" . utf-8)))
(setq-default buffer-file-coding-system 'utf-8-unix)
;; (global-undo-tree-mode)
;; (add-hook 'evil-local-mode-hook 'turn-on-undo-tree-mode)
(setq undo-tree-auto-save-history t)

(after! undo-tree
  (defadvice! +undo-tree-quiet-load-a (orig-fn &rest args)
    "Silence 'could not load undo-tree history' on file hash mismatch."
    :around #'undo-tree-load-history
    (let ((inhibit-message t))
      (apply orig-fn args))))

(setq gc-cons-threshold 100000000) ; Increase garbage collection threshold
(setq read-process-output-max (* 1024 1024)) ; Increase the
(setq max-specpdl-size 5000)      ; 限制调用栈深度
(setq max-lisp-eval-depth 5000)   ; 限制递归深度
(setq gc-cons-threshold 100000000); 临时提高 GC 阈值
(setq font-lock-maximum-decoration nil)
(setq font-lock-maximum-size 500000)  ; 限制大小


(map! :after evil
      :map evil-normal-state-map
      :ne "K" nil)
(map! :after evil
      :map evil-normal-state-map
      :ne "K" #'+workspace/switch-right)

(save-place-mode 1)
(menu-bar-mode -1)
(keyfreq-mode 1)
(keyfreq-autosave-mode 1)

(defun copy-buffer-file-name ()
  "Copy current buffer's file name with line number(s) to kill-ring.
  In normal mode: copies filename:line
  In visual mode: copies filename:start,end"
  (interactive)
  (when (buffer-file-name)
    (let ((filename (file-name-nondirectory (buffer-file-name)))
          (start-line (line-number-at-pos (if (region-active-p) (region-beginning) (point))))
          (end-line (and (region-active-p) (line-number-at-pos (region-end)))))
      (if (and (region-active-p) end-line (> end-line start-line))
          (kill-new (format "%s:%d,%d" filename start-line end-line))
        (kill-new (format "%s:%d" filename start-line)))
      (message "Copied: %s" 
               (if (and (region-active-p) end-line (> end-line start-line))
                   (format "%s:%d,%d" filename start-line end-line)
                 (format "%s:%d" filename start-line))))))

(defconst my/image-file-extensions
  '("png" "jpg" "jpeg" "gif" "tif" "tiff" "bmp" "webp" "heic" "heif")
  "Image file extensions copied to the clipboard as bitmap data.")

(defconst my/copy-image-script
  (concat "on run argv\n"
          "  set the clipboard to"
          " (read (POSIX file (item 1 of argv)) as «class PNGf»)\n"
          "end run")
  "AppleScript putting the image at argv 1 on the clipboard as a bitmap.")

(defconst my/copy-file-script
  (concat "on run argv\n"
          "  set the clipboard to (POSIX file (item 1 of argv))\n"
          "end run")
  "AppleScript putting the file at argv 1 on the clipboard as a reference.")

(defun my/applescript-succeeded-p (status)
  "Return non-nil when AppleScript process STATUS means success."
  (and (integerp status) (zerop status)))

(defun my/run-applescript (script &rest args)
  "Evaluate AppleScript SCRIPT with string ARGS passed as its `argv'."
  (apply #'call-process "osascript" nil nil nil "-e" script "--" args))

(defun my/image-file-p (path)
  "Return non-nil when PATH names a file with an image extension."
  (member (downcase (or (file-name-extension path) ""))
          my/image-file-extensions))

(defun my/copy-image-as-bitmap (path)
  "Put image PATH on the clipboard as bitmap data.
Fall back to converting PATH to PNG with `sips' when AppleScript cannot
decode it directly, as with some WebP files."
  (or (my/applescript-succeeded-p
       (my/run-applescript my/copy-image-script path))
      (let ((png (make-temp-file "emacs-copy-" nil ".png")))
        (unwind-protect
            (and (my/applescript-succeeded-p
                  (call-process "sips" nil nil nil
                                "-s" "format" "png" path "--out" png))
                 (my/applescript-succeeded-p
                  (my/run-applescript my/copy-image-script png)))
          (ignore-errors (delete-file png))))))

(defun copy-file-to-clipboard ()
  "Copy the current file itself to the system clipboard.
On macOS an image file is put there as bitmap data, so chat apps, browsers
and image editors can paste it; any other file is put there as a file
reference, which Finder and other file-aware apps can paste.  Animated
GIFs are reduced to their first frame.  Elsewhere the file path goes to
the kill ring."
  (interactive)
  (let* ((file (buffer-file-name))
         (path (and file (expand-file-name file))))
    (unless (and path (file-exists-p path))
      (user-error "Current buffer is not visiting an existing file"))
    (if (not (eq system-type 'darwin))
        (progn
          (kill-new path)
          (message "Copied file path to clipboard: %s" path))
      (let ((image (my/image-file-p path)))
        (unless (if image
                    (my/copy-image-as-bitmap path)
                  (my/applescript-succeeded-p
                   (my/run-applescript my/copy-file-script path)))
          (user-error "Failed to copy to clipboard: %s" path))
        (message "Copied %s to clipboard (%s)"
                 path (if image "bitmap data" "file reference"))))))

