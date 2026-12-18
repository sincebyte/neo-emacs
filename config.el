;;; Ensure Common Lisp extensions and sequence library are available
(require 'cl-lib)
(require 'seq)

(server-start)
(setq custom-file null-device)
;; 按屏幕分辨率自动匹配窗口位置与大小 (像素单位)
;; macOS 上 Emacs 报告的是逻辑分辨率(即系统"Looks like"值):
;;   1K = 1920x1080, 2K = 2560x1440, 4K = 3840x2160
;; 记录方法: emacsclient -e '(list (frame-parameter nil (quote left)) (frame-parameter nil (quote top)) (frame-pixel-width) (frame-pixel-height))'
;; 注意: 不要用 frame-resize-pixelwise, macOS 上开启后帧缩放会卡死
(defun my/detect-display-class ()
  "根据当前主屏逻辑分辨率返回类别: 1k / 2k / 4k / other."
  (let ((width (display-pixel-width))
        (height (display-pixel-height)))
    (cond ((and (>= width 3800) (>= height 2100)) '4k)
          ((and (>= width 2500) (>= height 1400)) '2k)
          ((and (>= width 1900) (>= height 1050)) '1k)
          (t 'other))))

(defvar my/window-geometry-table
  '(    (1k :left 172 :top 89 :width 1322 :height 806)
    (2k nil)   ; TODO 2K 显示器实测后填写
    (4k nil))  ; TODO 4K 显示器实测后填写
  "不同分辨率下的窗口几何参数(像素).
  :left/:top 为窗口左上角坐标, :width/:height 为内容区尺寸.
  条目为 nil 时回退为最大化窗口.")

(defun my/apply-window-geometry ()
  "探测当前屏幕分辨率, 自动应用匹配的窗口位置与大小."
  (when (display-graphic-p)
    (let* ((class (my/detect-display-class))
           (plist (cdr (assq class my/window-geometry-table)))
           (width (and plist (plist-get plist :width)))
           (height (and plist (plist-get plist :height))))
      (if (and width height)
          (progn
            (set-frame-position nil (plist-get plist :left) (plist-get plist :top))
            (set-frame-size nil width height t))
        (add-to-list 'default-frame-alist '(fullscreen . maximized))))))
(add-hook 'window-setup-hook #'my/apply-window-geometry)
(setq ns-use-proxy-icon nil)           ; 禁用代理图标
;; 139.9.4.83 是华为云上的测试服务器，只能从本机直连。
;; 本机的 http_proxy 指向 WWSS 的 Privoxy(127.0.0.1:10887)，Privoxy 会把非内网目标
;; 转给 WWSS 的 SOCKS 隧道，而隧道到该 IP 连不通；Privoxy 拿不到上游数据后想返回
;; no-server-data 错误页，模板文件又缺失，于是变成 500 Internal Privoxy Error。
;; 把该 IP 加进 no_proxy，让 Emacs 和子进程(curl 等)都直连。
(with-eval-after-load 'url
  ;; url-setup 会把 no_proxy 环境变量转成正则；没跑过的话先跑一次，
  ;; 否则下面只 push 一项会丢掉 localhost/内网等已有的直连规则。
  (unless url-setup-done (url-do-setup))
  (let* ((ip "139.9.4.83")
         (host-re (regexp-quote ip))
         (no-proxy (cdr-safe (assoc "no_proxy" url-proxy-services))))
    (unless (and no-proxy (string-match-p (regexp-quote host-re) no-proxy))
      (if no-proxy
          (setcdr (assoc "no_proxy" url-proxy-services)
                  (concat no-proxy "\\|" host-re))
        (push (cons "no_proxy" host-re) url-proxy-services)))
    (let ((env (or (getenv "no_proxy") "")))
      (unless (string-match-p host-re env)
        (setenv "no_proxy" (concat env (if (string= env "") "" ",") ip))))))
(setq frame-title-format '("")         ; 清空标题格式
      icon-title-format '(""))         ; 最小化时同样清空
;; full screen
;; (when (display-graphic-p)
;;   (add-hook 'window-setup-hook #'toggle-frame-fullscreen))
;; 普通字体设置
(if (eq system-type 'windows-nt)
    (progn (set-selection-coding-system 'utf-8)
           (setq doom-font (font-spec :family "Kode Mono" :size 24)
                 cjk-font "汉仪新人文宋W"
                 cjk-font-size 26))
  (progn (set-selection-coding-system 'utf-16le-dos)
         ;; (setq doom-font (font-spec :family "Kode Mono" :size 16 )
         (setq doom-font (font-spec :family "JetBrains Mono" :size 17 )
               cjk-font "方正悠宋+ GBK" 
               cjk-font-size 20)))

;; 设置大字体和可变字体
(setq doom-big-font (font-spec :family "JetBrains Mono" :size 20 )
      doom-variable-pitch-font (font-spec :family "JetBrains Mono"))
(defun my/setup-big-cjk-fonts ()
  "Setup CJK fonts for Doom Big Font Mode."
  (if (bound-and-true-p doom-big-font-mode) 
  (dolist (charset '(kana han symbol cjk-misc bopomofo))
    (set-fontset-font t charset (font-spec :family "方正悠宋+ GBK" :size 24 )))
  (dolist (charset '(kana han symbol cjk-misc bopomofo))
    (set-fontset-font t charset (font-spec :family "方正悠宋+ GBK" :size 20 )))))
(add-hook 'doom-big-font-mode-hook #'my/setup-big-cjk-fonts)

;; Set the padding between lines
;; (defvar line-padding 0.8)
;; (defun add-line-padding ()
;;   "Add extra padding between lines"

;;   ; remove padding overlays if they already exist
;;   (let ((overlays (overlays-at (point-min))))
;;     (while overlays
;;       (let ((overlay (car overlays)))
;;         (if (overlay-get overlay 'is-padding-overlay)
;;             (delete-overlay overlay)))
;;       (setq overlays (cdr overlays))))

;;   ; add a new padding overlay
;;   (let ((padding-overlay (make-overlay (point-min) (point-max))))
;;     (overlay-put padding-overlay 'is-padding-overlay t)
;;     (overlay-put padding-overlay 'line-spacing (* .1 line-padding))
;;     (overlay-put padding-overlay 'line-height (+ 1 (* .1 line-padding))))
;;   (setq mark-active nil))

;; (add-hook 'buffer-list-update-hook 'add-line-padding)
;;

;; vterm 与 modeline 完全一致：同字体 (JetBrains Mono)、同字号、同粗细。
;; 关键点：全局 default fontset 把私用区 U+E0A0..E0B3 映射到了
;; "Symbols Nerd Font Mono"（三角墨迹仅 ~101% em）。所以即使 face 里写
;; `:family "JetBrains Mono"'，Powerline 三角仍会从那个字体取，比色块矮、露出
;; 缺口。这里给 vterm 单独建一个 fontset，把该区间显式改回 JetBrains Mono：
;; 它的 U+E0B0 墨迹 132% em，正好等于自己的 132% 行盒，三角铺满色块；U+E0A0
;; 分支图标也与 modeline 同字形。只影响 vterm，不动 modeline / 其它 buffer。
(defface my/vterm-default nil
  "vterm 默认 face：与 modeline 相同的 JetBrains Mono。")

(defvar my/vterm-fontsets nil
  "vterm fontset 缓存：(SIZE . FONTSET-NAME)。")
(defun my/vterm-fontset (size)
  "建/取 vterm 专用 fontset：Powerline 区间强制用 JetBrains Mono。"
  (or (cdr (assq size my/vterm-fontsets))
      (let ((name (format "fontset-vterm%d" size)))
        ;; XLFD 必须写全 14 段，否则 `create-fontset-from-fontset-spec' 报错。
        (create-fontset-from-fontset-spec
         (format "-*-JetBrains Mono-normal-*-*-*-%d-*-*-*-*-*-%s" size name))
        (set-fontset-font name '(#xe0a0 . #xe0b3)
                          (font-spec :family "JetBrains Mono" :size size))
        (push (cons size name) my/vterm-fontsets)
        name)))

(defun my/vterm-apply-font (size)
  "vterm 默认 face = JetBrains Mono SIZE pt + JetBrains Powerline，buffer 局部 remap。"
  (if (display-graphic-p)
      (set-face-attribute 'my/vterm-default nil
                          :family "JetBrains Mono"
                          :height (* size 10)
                          :fontset (my/vterm-fontset size))
    ;; 终端只认终端自己设的字体，:fontset 赋值会抛
    ;; "Window system is not in use or not initialized"，这里只留字族名。
    (set-face-attribute 'my/vterm-default nil
                        :family "JetBrains Mono"
                        :height 'unspecified
                        :fontset 'unspecified))
  (setq-local face-remapping-alist '((default my/vterm-default default))))

;; 设置不同模式下的字体
(defun my-set-font-for-mode ()
  (if (bound-and-true-p doom-big-font-mode)
    ;; 大号字
    (cond
     ((derived-mode-p 'python-mode)
      (setq-local face-remapping-alist '((default (:family "Fira Code" :height 210) default))))
     ((derived-mode-p 'company-mode)
      (setq-local face-remapping-alist '((default (:family "Fira Code" :height 210) default))))
     ((derived-mode-p 'java-ts-mode)
      (setq-local face-remapping-alist '((default (:family "Noto Sans Mono" :height 210) default))))
     ((derived-mode-p 'sparkweather-mode)
      (setq-local face-remapping-alist '((default (:family "SF Mono" :height 210) default))))
     ((derived-mode-p 'vterm-mode)
      (my/vterm-apply-font 20)))
    ;; 小号字
    (cond
     ((derived-mode-p 'python-mode)
      (setq-local face-remapping-alist '((default (:family "Fira Code" :height 170) default))))
     ((derived-mode-p 'company-mode)
      (setq-local face-remapping-alist '((default (:family "Fira Code" :height 170) default))))
     ((derived-mode-p 'java-ts-mode)
      (setq-local face-remapping-alist '((default (:family "Noto Sans Mono" :height 170) default))))
     ((derived-mode-p 'sparkweather-mode)
      (setq-local face-remapping-alist '((default (:family "SF Mono" :height 160) default))))
     ((derived-mode-p 'vterm-mode)
      (my/vterm-apply-font 17)))))

(add-hook 'after-change-major-mode-hook #'my-set-font-for-mode)

;; vterm 命令行左侧总空出一小列：那不是 fish 提示符，而是 Doom popup 给弹窗加的
;; 「内边距」（window margin）。vterm 缓冲区被当作 popup（底部 side window）显示，
;; `+popup-adjust-margins-h' 会给这种弹窗窗口左右各加 `+popup-margin-width'
;; （本 fork 默认 1 个字符 ≈10px）的 margin。这正是「单独一个窗口时没有、分屏/
;; 弹窗时才有」的原因——单独满屏时它不是 popup，就没有内边距。
;; 下面保证 vterm 窗口永远既没有 fringe 也没有 margin；其它 buffer 的 diff-hl
;; 左侧 fringe 竖线不受影响（只针对 vterm）。
(defun my/vterm-hug-left ()
  "让当前 vterm 的命令提示符贴到窗口最左边（fringe=0，margin=0）。
对配置生效前创建、mode hook 不会再跑的旧 vterm，可 `M-x my/vterm-hug-left' 手动调用。"
  (interactive)
  (setq-local left-fringe-width 0
              right-fringe-width 0
              left-margin-width 0
              right-margin-width 0)
  (dolist (win (get-buffer-window-list (current-buffer) nil t))
    (set-window-fringes win 0 0)
    (set-window-margins win 0 0)))

(add-hook 'vterm-mode-hook #'my/vterm-hug-left)

;; 复用已有 vterm / 分屏等路径：显示 vterm 时清掉该窗口遗留的 fringe/margin。
(defun my/vterm-zero-left-padding-a (orig window buffer &optional keep-margins)
  "显示 vterm 的窗口，fringe 与 margin 都清零。"
  (prog1 (funcall orig window buffer keep-margins)
    (when (and (window-live-p window)
               (buffer-live-p (get-buffer buffer))
               (with-current-buffer buffer (derived-mode-p 'vterm-mode)))
      (set-window-fringes window 0 0)
      (set-window-margins window 0 0))))
(advice-add 'set-window-buffer :around #'my/vterm-zero-left-padding-a)

;; 兜底：任何给 vterm 窗口设 margin 的代码（首当其冲是 popup 的
;; `+popup-adjust-margins-h'）一律被强制为 0，提示符就不会被内边距推开。
(defun my/vterm-no-margins-a (fn window left &optional right)
  "vterm 窗口的 window margin 恒为 0。"
  (let ((win (or window (selected-window))))
    (if (and (window-live-p win)
             (with-current-buffer (window-buffer win)
               (derived-mode-p 'vterm-mode)))
        (funcall fn win 0 0)
      (funcall fn window left right))))
(advice-add 'set-window-margins :around #'my/vterm-no-margins-a)

(defun my/fix-line-number-face ()
  (set-face-attribute 'line-number nil :family "JetBrains Mono" :weight 'normal :slant 'italic )
  (let* ((hl-bg (face-attribute 'hl-line :background nil t))
         (bg (if (memq hl-bg '(unspecified nil))
                 (or (face-attribute 'default :background nil t) "#222225")
               hl-bg)))
    (set-face-attribute 'line-number-current-line nil
                        :family "JetBrains Mono" :weight 'normal :slant 'italic
                        :background bg)))
(add-hook 'display-line-numbers-mode-hook #'my/fix-line-number-face)

;; 设置 minibuffer 中的字体
(defun my-set-font-for-minibuffer ()
  (if (bound-and-true-p doom-big-font-mode)
      (setq-local face-remapping-alist '((default (:family "M PLUS Code Latin 50" :height 210) default)))
    (setq-local face-remapping-alist '((default (:family "M PLUS Code Latin 50" :height 170) default))))
  (redraw-frame (selected-frame)))
(add-hook 'minibuffer-setup-hook #'my-set-font-for-minibuffer)

;; (progn (set-selection-coding-system 'utf-16le-dos)
;;        (setq doom-font (font-spec :family "Kode Mono" :size 20 )
;;              cjk-font "仓耳今楷01-9128"
;;              cjk-font-size 24)))

(defun init-cjk-fonts()
  (when (display-graphic-p) (eq (framep (selected-frame)) 'x)
        (dolist (charset '(kana han cjk-misc bopomofo))
          (set-fontset-font (frame-parameter nil 'font)
                            charset (font-spec :family cjk-font :size cjk-font-size)))))
(add-hook 'doom-init-ui-hook 'init-cjk-fonts)

;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-unicode-font' -- for unicode glyphs
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
;; (load-theme 'kaolin t)
;; (color-theme-sanityinc-tomorrow-night)
;; (setq doom-theme 'kaolin-bubblegum)
;; (setq doom-theme 'sanityinc-tomorrow-eighties)
;; (setq doom-theme 'doom-winter-is-coming-dark-blue)
;; (after! doom-themes
;;   (load-theme 'doom-winter-is-coming-dark-blue t))

;; 主题里 org-block / org-table 常带一层比 `default' 背景更亮的底色(如 kaolin 的
;; bg2 #222225、tokyonight 的 bg-dark)，这里把它们统一成 `default' 的背景色，去掉那层底色。
(defun my/org-unify-block-table-bg (&rest _)
  "把 org 代码块、表格等的背景统一为 `default' 背景色。"
  (let ((bg (face-attribute 'default :background nil t)))
    (dolist (face '(org-table
                    org-table-row
                    org-block
                    org-block-begin-line
                    org-block-end-line
                    org-inline-src-block))
      (when (facep face)
        (set-face-attribute face nil :background bg :extend t)))))

(add-hook 'doom-load-theme-hook
          (lambda ()
            (set-face-attribute 'help-key-binding nil :box nil)
            (my/org-unify-block-table-bg)))

;; TokyoNight 主题由 packages.el 安装 (xuchengpeng/tokyonight-themes)，首次需 `doom sync'。
;; 4 套配色: tokyonight-night / tokyonight-storm / tokyonight-moon / tokyonight-day，
;; 换配色只改下面这一行。改调色板则在加载前设 `tokyonight-<style>-palette-overrides'。
(load-theme 'tokyonight-night t)

;; Doom 默认开启 window-divider-mode（doom-emacs.el），它在【上下】相邻窗口之间也画
;; 一条 1px 横线；在 modeline 与回显区之间，那就是那条多余的有色横线（主题给的颜色
;; 是 #414868）。上下窗口本来各有一条 modeline 做分隔、modeline 与回显区的背景也已有
;; 色差，所以底部横线是多余的：这里把它的宽度设为 0，只保留左右分屏的竖线。
(setq window-divider-default-bottom-width 0)
;; 已经开着 window-divider-mode 时（例如 M-x doom/reload），立即重算一次宽度。
(when (bound-and-true-p window-divider-mode)
  (window-divider-mode -1)
  (window-divider-mode 1))

;; org 的 face 要等 org 真正加载时才定义（此时主题可能已加载完），
;; 所以 org 加载后再统一一次背景。
(after! org
  (my/org-unify-block-table-bg))
;; avy 跳转提示字符：保留 avy 自带的彩色底框，同时让它不透明。
;; 毛玻璃的 alpha 只作用于"非默认字形背景"，带底色的 avy 标签因此会被一起透明化。
;; 打上 `:ns-opaque-background t' 后，原生层 (ns_alpha_glyphs_background_alpha)
;; 会对这些 face 跳过 alpha，底框保持 100% 不透明，看起来更清晰。
;; 依赖 emacs-plus@31 编译时带 ns-opaque-background-faces.patch（见 ~/.config/emacs-plus）。
(after! avy
  (dolist (face '(avy-lead-face avy-lead-face-0 avy-lead-face-1 avy-lead-face-2))
    (set-face-attribute face nil
                        :foreground "#000000"
                        :weight 'bold
                        :ns-opaque-background t)))


;; (setq initial-frame-alist '((height . 50)))
;; (add-to-list 'initial-frame-alist '(top . 10))
;; (add-to-list 'initial-frame-alist '(left . 10))

;; (set-frame-size (selected-frame) (cons 60 (/ (window-inside-pixel-edges)(selected-frame))) nil)
;; (setq initial-frame-alist '((top . 0) (left . 0) (width . 100) (height . maximized)))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type nil)

;; 后台自动重载磁盘上被外部改写的文件（例如 OpenCode 在你正编辑时改动了同一文件）。
;; 关键点：`global-auto-revert-mode' 是次要模式，必须“调用函数”来开启；
;; 用 `setq' 设置同名变量只会改值，不会安装任何计时器/钩子，等于没开。
(after! autorevert
  (setq auto-revert-verbose nil      ; 重载时不刷 "Reverting buffer ..." 消息
        auto-revert-use-notify t     ; 优先用文件通知，改动后近乎即时重载
        auto-revert-interval 2)      ; 通知不可用时的轮询兜底间隔（默认 5s）
  (global-auto-revert-mode 1))


;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(setq package-archives '(( "gnu"    . "http://mirrors.tuna.tsinghua.edu.cn/elpa/gnu/"   )
                         ( "org-cn" . "http://mirrors.tuna.tsinghua.edu.cn/elpa/org/"   )
                         ( "melpa"  . "http://mirrors.tuna.tsinghua.edu.cn/elpa/melpa/" )))

(map! :nv  "; x"      'execute-extended-command              )
(map! :nve "; g"      'evil-last-non-blank                   )
(map! :nve "; a"      'evil-first-non-blank                  )
(map! :ne  "f"        'evil-avy-goto-char                    )
(map! :ne  "C-j"      'evil-scroll-down                      )
(map! :ne  "C-k"      'evil-scroll-up                        )
(map! :n   "L"        'evil-join                             )
(map! :ne  "SPC f w"  'ace-window                            )
(map! :nve "; e"      'er/expand-region                      )
(map! :ne  "M-j"      'drag-stuff-down                       )
(map! :ne  "M-k"      'drag-stuff-up                         )
(map! :ne  "; w"      'save-buffer                           )
(map! :ne  "; b"      'switch-to-buffer                      )
(map! :ne "; d"       'opencode-toggle-maximize-or-agent-shell )
(map! :ne  "; q"      'ace-window       )

;; Dirvish: `; f` 打开时记住来源 buffer，`q` 退出时回到它。
;; 不能依赖 dirvish 自己的 `dv-winconf`：Doom 设置了
;; `dirvish-reuse-session 'open`，会话被复用时那个 window configuration
;; 可能还是上一次打开 dirvish 时的旧布局，于是按 q 会显示当时那个
;; 文件，而不是 `; f` 之前正在看的文件。
(defvar-local my/dirvish-origin-buffer nil
  "Buffer from which the current Dirvish session was opened.")

(defun my/dirvish-here ()
  "Open Dirvish in `default-directory', remembering the current buffer.
Also handles the case where `dirvish' reuses an existing session instead of
displaying a new buffer in the selected window."
  (interactive)
  (let ((origin (current-buffer)))
    (dirvish)
    (when-let* ((dv (dirvish--get-session 'type 'default))
                (idx (cdr (dv-index dv)))
                ((buffer-live-p idx)))
      (with-current-buffer idx
        (setq my/dirvish-origin-buffer origin)))))

(defun my/dirvish-quit-and-return ()
  "Quit Dirvish and go back to the buffer it was opened from."
  (interactive)
  (let ((origin my/dirvish-origin-buffer))
    (dirvish-quit)
    (when (and (buffer-live-p origin)
               (not (eq (window-buffer) origin)))
      (if-let* ((win (get-buffer-window origin (selected-frame))))
          (select-window win)
        (switch-to-buffer origin)))))

(map! :ne  "; f"      'my/dirvish-here                       )
;; 放在 `after! dirvish` 里，确保晚于 dired 模块自身的 `q`/`; f` 绑定执行。
(after! dirvish
  (map! :map dirvish-mode-map
        :n  "q"    #'my/dirvish-quit-and-return
        :ne "; f"  #'+dired/quit-all))
(map! :n   "SPC t n"  '+workspace/new                        )
(map! :n   "SPC f n"  'copy-buffer-file-name                 )
(map! :v   "SPC f n"  'copy-buffer-file-name                 )
(map! :n   "SPC f g"  'copy-file-to-clipboard                )
;; (map! :nv  "SPC d"    'aidermacs-transient-menu              )

(map! :n   "K"        '+workspace/switch-right               )
(map! :n   "J"        '+workspace/switch-left                )
(map! :vn  "g l"      'ialign                                )
(map! :ie  "C-h"     #'backward-delete-char-untabify         )
(general-def          'insert "C-h"    'delete-backward-char )
(keyboard-translate ?\C-h ?\C-?                              )

(map! :after evil
      :map evil-insert-state-map
      "TAB" nil)
(map! :after evil
      :map evil-normal-state-map
      "K" nil)
(map! :after evil
      :map evil-normal-state-map
      "K" '+workspace/switch-right)
(map! :after evil
      :map evil-insert-state-map
      "TAB" #'yas-expand)

(setq
 kill-do-not-save-duplicates                t  ;不向kill-ring中加入重复内容
 save-interprogram-paste-before-kill        t  ;将系统剪切板的内容放一份到kill-ring中，
 user-private-dir                           "~/org/org-roam/emacs/command/doom/config/" ;; load your privacy config
 ;; user-private-dir                           "~/.doom.d/neoemacs/" ;; load your privacy config
 )

(setq byte-compile-warnings '(cl-functions)
      warning-minimum-level :error
      warning-suppress-types '((obsolete) (cl-functions))
      display-time-default-load-average nil
      emacs-module-root "/Applications/Emacs.app/Contents/Resources/include")
(with-eval-after-load 'ejc-sql
  (add-to-list 'warning-suppress-types '(obsolete)))
(with-eval-after-load 'npm-mode
  (add-to-list 'warning-suppress-types '(cl-functions)))

;; (setq +format-on-save-disabled-modes (add-to-list '+format-on-save-disabled-modes 'web-mode))
;; (transwin-toggle)

(use-package ultra-scroll
  :defer 5
  :load-path "~/.doom.d/neoemacs/ultra-scroll/"
  :init
  (setq scroll-conservatively 101 ; important!
        scroll-margin 0)
  :config
  (ultra-scroll-mode 1))

(add-to-list 'load-path          user-private-dir )
(add-to-list 'load-path          "~/.doom.d/"     )
(use-package! db-work                             )
(load "keymap.el")

(map! :after dired
      :map dired-mode-map
      :ne "J" nil)
(map! :after dired
      :map dired-mode-map
      :ne "J" #'+workspace/switch-left)

;; (setq transient-show-during-minibuffer-read t)
(let ((lfile (concat doom-local-dir "straight/repos/transient/lisp/transient.el")))
  (if (file-exists-p lfile)
      (load lfile)))

(after! evil
  (defun +evil-normal-in-eshell-on-window-change (_win)
    "当切换到 eshell 窗口时，自动进入 evil normal 状态。"
    (when (derived-mode-p 'eshell-mode)
      (delete-other-windows)
      (evil-normal-state)))
  (add-hook 'window-selection-change-functions
            #'+evil-normal-in-eshell-on-window-change))

(require 'acp)
(require 'agent-shell)

;; agent-shell 渲染 Markdown 时会把 `![](https://...)' 远程图片同步下载到
;; ~/Library/Caches/agent-shell/content/（文件名是 URL 的 md5）。搜索新闻时
;; 回答里动辄几十张配图，全部落到缓存目录，而且下载发生在 `display-graphic-p'
;; 判断之前——即使图片最终没显示出来也照样下载。
;; 覆盖掉下载函数后不再写缓存，远程图片退化为可点击、用浏览器打开的链接。
(advice-add 'agent-shell-markdown--fetch-remote-image :override #'ignore)

(use-package! redis)
(use-package! msgpack)
(use-package! tramp-rpc)
(setq tramp-rpc-deploy-git-build-policy 'release)
(setq tramp-rpc-deploy-local-cache-directory "~/.doom.d/neoemacs/tramp-rpc-binaries")


;; (add-to-list 'load-path "/Users/van/.doom.d/neoemacs/animation.el/")
;; (require 'text-glow)
;; (text-glow-mode 1)
;; (metal-loader-load "/Users/van/.doom.d/neoemacs/animation.el/glitch-effect.metallib")
(add-to-list 'load-path "/path/to/clutch")
(require 'clutch)

;; 内网 MySQL（10.100.10.102:3306，8.0.25）服务端用的是首次启动自动生成的证书，
;; CN 是 "MySQL_Server_8.0.25_Auto_Generated_CA_Certificate"，且我们按 IP 连接，
;; 主机名校验也不可能通过。mysql.el 的 `mysql-tls-verify-server' 默认为 t，
;; 会同时对证书链和主机名做校验，握手必然失败。
;; 而 8.0 默认的 caching_sha2_password 在明文连接下无法完成 full authentication，
;; mysql.el 会自动改用 TLS 重连，所以不能靠 `:ssl-mode disabled' 绕过。
;; 内网自签场景下关掉服务端证书校验即可（仍使用加密链路，只是不验证对端身份）。
(setq mysql-tls-verify-server nil)

(when (eq system-type 'darwin)
  (defun my/refocus-emacs ()
    (ignore-errors
      (ns-do-applescript "tell application \"Emacs\" to activate")
      (select-frame-set-input-focus (selected-frame))))
  (add-hook 'window-setup-hook
            (lambda ()
              (run-with-idle-timer 0.5 nil #'my/refocus-emacs)
              (run-with-idle-timer 1.5 nil #'my/refocus-emacs)
              (run-with-idle-timer 3.0 nil #'my/refocus-emacs)))
  (add-hook 'after-make-frame-functions
            (lambda (frame)
              (run-with-idle-timer 0.2 nil
                (lambda () (select-frame-set-input-focus frame))))))

;; macOS Liquid Glass (原生 NSGlassEffectView 玻璃/模糊背景) —— 已启用
;; 标题栏与内容区共用同一层玻璃、同样有毛玻璃、零色差。玻璃视图本身就覆盖整个窗口
;; （含标题栏），但 AppKit 的 NSTitlebarBackgroundView 会盖住标题栏且无法被可靠染色；
;; 补丁在启用玻璃时隐藏它，并在标题栏区域叠一层与内容区默认 face 完全相同的
;; theme @ alpha_background，于是标题栏 = 玻璃 + 主题色，与内容区逐像素一致。
;; （仅靠 salih/ns-transparent-titlebar=t 不够：标题栏仍是平色、无毛玻璃。）
;; 整体不透明度约 50%（预设 macos-glass-regular 的 :alpha=0.50），即约 50% 透视。
;; 玻璃材质：clear（比 regular 更清透、模糊更轻）。
;; modeline 与 echo area(minibuffer) 保持实色（补丁按 mode_line_p / MINI_WINDOW_P 判定），
;; hl-line/选区等其余"字形背景"仍随玻璃半透明。
;; 想临时关掉：M-x salih/toggle-glass。
;; 依赖: emacs-plus@31 编译时应用 frame-transparency + ns-glass-effect 补丁
;;   ~/.config/emacs-plus/build.yml
;;   ~/.config/emacs-plus/ns-glass-effect.patch
;; 源码: https://github.com/larrasket/emacs-liquid-glass
;; 用法: M-x salih/set-glass-style / salih/toggle-glass / salih/set-glass
;; 只在图形界面下加载：终端里没有原生毛玻璃/alpha，iTerm2 自身的透明也不受
;; Emacs 控制，加载这套代码没有意义，反而会白白增加启动时间。
(add-to-list 'load-path "~/.doom.d/lisp")
(when (display-graphic-p)
  (require 'lr-macos-glass))

;; Corfu 弹框透明化（macOS）
;; 候选窗是独立 child frame，macOS 下就是独立 NSWindow；创建时会从
;; `default-frame-alist' 继承主窗口的毛玻璃参数（alpha-background 0.5 +
;; ns-glass-material clear），弹框区域里因此又叠了一层 NSGlassEffectView，
;; 于是 alpha 调多小都看着发实。这里在 frame 建好后单独处理弹框：关掉它
;; 自己的玻璃层，只保留 alpha 混合，弹框才能透出后面的代码。
;; my/corfu-popup-alpha：1.0 = 不透明，0.0 = 全透明；0.18 约 70% 透光
;; （frame 背景与字形背景各混合一次，实际比这个数值更实一点）。想更实调大
;; （0.3），想更透调小（0.1）。选中行的 `corfu-current' 仍由 java/eglot
;; 模块里的 `:ns-opaque-background t' 保持不透明，保证可读性。
(defvar my/corfu-popup-alpha 0.78
  "Opacity of the Corfu popup background.
1.0 is opaque, 0.0 is fully transparent; 0.18 is roughly 70% see-through.")

(defun my/corfu-popup-transparency (frame)
  "Apply translucent frame parameters to the Corfu child FRAME.
Only the popup frame is touched; the main frame keeps the macOS glass."
  (when (and (eq system-type 'darwin) (display-graphic-p frame))
    (modify-frame-parameters
     frame
     `((alpha-background . ,my/corfu-popup-alpha)
       (ns-alpha-glyphs-alpha . ,my/corfu-popup-alpha)
       ;; 弹框自己的玻璃层会把背景刷实，必须关掉。child NSWindow 没有
       ;; 标题栏，`ns_update_glass_titlebar' 会直接返回，不会影响主窗口。
       (ns-glass-material . nil))))
  frame)

(after! corfu
  (advice-add 'corfu--make-frame :filter-return #'my/corfu-popup-transparency))

;; 覆盖 doom+ 默认实现: yank 路径时不用 ~ 缩写, 保持绝对路径
(defun my/yank-buffer-path-full (&optional root)
  "Copy the current buffer's absolute path to the kill ring."
  (interactive)
  (if-let* ((filename (or (buffer-file-name (buffer-base-buffer))
                          (bound-and-true-p list-buffers-directory))))
      (let ((path (if root
                      (file-relative-name filename root)
                    filename)))
        (kill-new path)
        (if (string= path (car kill-ring))
            (message "Copied path: %s" path)
          (user-error "Couldn't copy filename in current buffer")))
    (error "Couldn't find filename in current buffer")))

(advice-add '+default/yank-buffer-path :override #'my/yank-buffer-path-full)

;;; TRAMP / 退出行为：只对“有未保存改动的远程 buffer”逐个询问，绝不卡住
;; 退出一共有两处会访问远程：
;;  A. Doom 把 `recentf-cleanup' 挂在 `kill-emacs-hook' 上（doom-emacs.el），而默认的
;;     `recentf-keep-default-predicate' 会对“连接已建立”的远程文件调用 `access-file'。
;;  B. `diff-hl-mode' / `flycheck-mode' 会在空闲计时器/钩子里通过 vc 在远程执行
;;     git 等命令（日志里的 process.run 超时即来自此）。退出流程弹窗时这些计时器
;;     仍会触发，导致卡死。
;; 下面先堵 A（让 recentf 保留远程条目但绝不探测），再在退出前拆掉 B。
;; 退出行为：没有改动的远程 buffer 不询问、直接随退出关闭；有未保存改动的远程
;; buffer 才逐个弹菜单，让用户选择 保存 / 不保存并关闭 / 取消退出。不使用任何检测/
;; 确认定时器；只在退出期间把连接超时压到 5s，让不可达连接尽快失败而不是等 60s。
(defun my/recentf-keep (file)
  "本地文件检查可读性；远程文件直接保留，绝不发起 I/O。"
  (if (file-remote-p file) t (file-readable-p file)))

(after! recentf
  (setq recentf-keep '(my/recentf-keep))
  ;; 无论谁调用 `recentf-cleanup'（含 TRAMP 的清理钩子），都强制不探测远程文件：
  ;; 否则默认谓词会对“连接已建立”的远程路径调用 `access-file'，VPN 断后逐个超时。
  (defun my/recentf-cleanup-keep-remote (orig &rest args)
    (let ((recentf-keep '(my/recentf-keep)))
      (apply orig args)))
  (advice-add 'recentf-cleanup :around #'my/recentf-cleanup-keep-remote))

;; TRAMP 在清理连接时（tramp-recentf-cleanup / tramp-recentf-cleanup-all）会把
;; 对应的远程条目从 recentf 里删掉，并打印一长串 "File ... removed from the recentf
;; list"。这既是退出时刷屏的来源，也会把你明确想保留的远程路径删掉。置为 no-op，
;; 让 recentf 只记录路径、远程条目永久保留。
(with-eval-after-load 'tramp-integration
  (advice-add 'tramp-recentf-cleanup :override #'ignore)
  (advice-add 'tramp-recentf-cleanup-all :override #'ignore))

;; Flycheck：这些 major mode 根本没有任何可用的 checker（org-lint 在 org 模块里
;; 已被禁用，clutch-mode 也没有），全局开启只会在 *Messages* 里反复刷
;; "Flycheck: no syntax checker for X can run here"。用 `flycheck-global-modes'
;; 直接排除，连 flycheck-mode 都不会在这些 buffer 里开启。
(after! flycheck
  (setq flycheck-global-modes
        '(not org-mode clutch-mode clutch-redis-mode)))

;; 关掉所有会在空闲计时器/钩子里通过 TRAMP 跑远程命令的次要模式
(defun my/disable-remote-touching-modes ()
  "关闭会在退出流程中触发远程访问的全局与本地次要模式。"
  (dolist (mode '(global-diff-hl-mode global-flycheck-mode))
    (when (and (boundp mode) (symbol-value mode))
      (ignore-errors (funcall mode -1))))
  (dolist (buffer (buffer-list))
    (when (buffer-live-p buffer)
      (with-current-buffer buffer
        (when (and buffer-file-name (file-remote-p buffer-file-name))
          (dolist (mode '(diff-hl-mode flycheck-mode auto-revert-mode))
            (when (and (boundp mode) (symbol-value mode))
              (ignore-errors (funcall mode -1)))))))))

(defun my/remote-modified-buffers ()
  "返回所有已修改的远程 (TRAMP) 文件 buffer。"
  (seq-filter
   (lambda (buffer)
     (let ((file (buffer-file-name buffer)))
       (and file
            (file-remote-p file)
            (buffer-modified-p buffer))))
   (buffer-list)))

(defun my/confirm-remote-buffers-before-exit ()
  "退出前逐个询问已修改的远程 buffer，由用户决定保存/不保存/取消退出。
没有改动的远程 buffer 不会被询问，直接随退出关闭。全程无任何定时器/超时。"
  (dolist (buffer (my/remote-modified-buffers))
    (when (buffer-live-p buffer)
      (with-current-buffer buffer
        (let ((file buffer-file-name))
          (pcase (car (read-multiple-choice
                       (format "远程文件已修改：%s" file)
                       '((?s "save"    "保存该文件")
                         (?n "no-save" "放弃修改并关闭该文件")
                         (?c "cancel"  "取消退出 Emacs"))))
            (?s
             (condition-case err
                 (progn
                   (save-buffer)
                   (message "已保存：%s" file))
               (error
                (message "保存失败：%s（%s）" file err)
                (if (yes-or-no-p
                     (format "保存 %s 失败，放弃修改并继续退出？ " file))
                    (set-buffer-modified-p nil)
                  (user-error "退出已取消")))))
            (?n (set-buffer-modified-p nil))
            (?c (user-error "退出已取消"))))))))

(defun my/save-buffers-kill-emacs-a (orig &rest args)
  "退出前先拆掉远程访问，再走标准退出流程；若退出被取消则恢复。"
  (let ((diff-hl-was (and (boundp 'global-diff-hl-mode)
                          (symbol-value 'global-diff-hl-mode)))
        (flycheck-was (and (boundp 'global-flycheck-mode)
                           (symbol-value 'global-flycheck-mode)))
        (tramp-verbose 0)
        ;; 退出时把连接超时压到 5s：VPN 已断时不再等默认 60s 才失败（可自行调整）
        (tramp-connection-timeout 5)
        (remote-file-name-inhibit-cache t)
        ;; 退出期间禁用 VC，避免保存/关闭远程文件时再触发 vc 的远程 git 调用
        (vc-handled-backends nil))
    (unwind-protect
        (progn
          (my/disable-remote-touching-modes)
          (my/confirm-remote-buffers-before-exit)
          ;; `non-essential' 让 TRAMP 在退出期间不再为远程操作阻塞/重连
          (let ((non-essential t))
            (apply orig args)))
      ;; 只有退出被取消（没有真正 kill-emacs）时才会执行到这里
      (when diff-hl-was (ignore-errors (global-diff-hl-mode 1)))
      (when flycheck-was (ignore-errors (global-flycheck-mode 1))))))
(advice-add 'save-buffers-kill-emacs :around #'my/save-buffers-kill-emacs-a)

;; 兜底：即使从其它路径直接 kill-emacs，也先关掉远程相关模式
(add-hook 'kill-emacs-hook #'my/disable-remote-touching-modes -95)

;;; Git gutter(左侧改动竖线)在较高行之间断裂的修复
;; 现象(见截图)：`vc-gutter +pretty' 把"改动行"画成左侧 fringe 里的一条灰色竖条；
;;   当有连续多行改动时，相邻竖条之间会出现缝隙，竖线看起来是断开的。
;; 原因：该竖条是一个 fringe 位图，高度由 `(frame-char-height)' 决定(≈22px，基于帧
;;   默认的拉丁字体 JetBrains Mono 17)。但正文里只要含有 CJK 字体(方正悠宋 20pt)
;;   或 org 标题/表格等更高字体的行，实际行高就会更高(实测普通 CJK 行≈23px、
;;   org 表格行≈27px、标题≈25px)。竖条只画满 22px，画不满整行，于是相邻改动行之间
;;   留下缝隙。此处 `line-spacing' 为 nil、也没
;;   有 text-scale，所以 doom+ 现有的补偿逻辑（只补 line-spacing/text-scale）覆盖不到。
;; 修复：把 `diff-hl-bmp-middle' 这个纯色竖条位图做得足够高(整列仍然同色)。Emacs 绘制
;;   时会按行高居中裁剪到当前这一行(见 src/fringe.c 的 draw_fringe_bitmap_1 与
;;   nsterm.m 的 ns_draw_fringe_bitmap)，因此它会自动填满任意行高 —— 相邻改动行的
;;   竖条便首尾相接。字体、字号、行距都不做任何改动。
(defun my/vc-gutter-fix-fringe-height (&rest _)
  "把 diff-hl 的改动竖线位图加高, 使其填满整行, 消除相邻改动行之间的断裂。"
  (when (and (display-graphic-p)
             (boundp 'diff-hl-side)
             (boundp 'diff-hl-bmp-max-width))
    (let* ((w (min (or (frame-parameter nil
                                       (intern (format "%s-fringe" diff-hl-side)))
                      diff-hl-bmp-max-width)
                   diff-hl-bmp-max-width))
           (w (if (zerop w) diff-hl-bmp-max-width w))
           ;; 只要比"最高的一行"更高即可; 多出的部分由 Emacs 裁剪, 所以给足余量。
           (h (min 255 (max 64 (* 6 (frame-char-height)))))
           (half-w (1- (/ w 2)))
           (row (string-to-number
                 (concat (make-string half-w ?1)
                         (make-string (- w half-w) ?0))
                 2)))
      (define-fringe-bitmap 'diff-hl-bmp-middle
        (make-vector h row) nil nil 'center))))

;; 后加入的 :after advice 会后执行, 因此这里会覆盖 doom+ 的 +pretty 位图高度。
(after! diff-hl
  (advice-add 'diff-hl-define-bitmaps :after #'my/vc-gutter-fix-fringe-height)
  ;; 位图是全局对象, 立即重定义一次即可生效, 无需等下一次 diff-hl 刷新。
  (my/vc-gutter-fix-fringe-height))

;; 上面修的是竖线的"长度", 这里修的是竖线的"颜色"。tokyonight 主题把 diff-hl 的
;; 三个 face 写成 `:foreground 背景色 + :background 填充色'(见 tokyonight-themes.el
;; 里的 diff-hl-change/delete/insert), 而 doom+ 的 +pretty 又会把它们的
;; :background 清成 nil(避免整行染色)。两个合起来的结果是: foreground 等于背景色,
;; 而 fringe 位图正是用 foreground 画的 —— 于是工作区改动、新增、删除的竖线全部
;; 隐形, 与"改没改"无关。这里按 hunk 类型给一个可见的 foreground(配色取 tokyonight
;; 原本给这三个 face 的背景色), background 继续留空。
(defun my/vc-gutter-visible-faces-h ()
  "让 diff-hl 在 fringe 里画出的改动竖线真正可见。"
  (dolist (c '((diff-hl-change           . "#e0af68") ; yellow
               (diff-hl-insert           . "#9ece6a") ; green
               (diff-hl-delete           . "#f7768e") ; red
               ;; show-staged-changes 为 nil 时, 已 stage 的改动走 reference 系列
               (diff-hl-reference-change . "#e0af68")
               (diff-hl-reference-insert . "#9ece6a")
               (diff-hl-reference-delete . "#f7768e")))
    (when (facep (car c))
      (set-face-attribute (car c) nil :foreground (cdr c) :background nil))))

;; 换主题后主题会重新定义这些 face, 所以挂在主题加载钩子上, 而不是只在启动时设一次。
(add-hook 'doom-load-theme-hook #'my/vc-gutter-visible-faces-h)
(after! diff-hl
  (my/vc-gutter-visible-faces-h))

;;; Git gutter: 终端里用彩色竖条代替 + / ! / - 字符
;; 现象(见截图)：图形界面里 diff-hl 用 fringe 位图画一条彩色竖条；在终端
;; (emacs -nw) 里没有 fringe，`diff-hl-fallback-to-margin' 会自动改用 margin，
;; 并画 `diff-hl-margin-symbols-alist' 中的字符：新增 "+"、修改 "!"、删除 "-"。
;; 这里把符号统一换成块字符"▌"(左半块)，用前景色画出竖条，宽度约为整格的一半，
;; 和图形界面/VSCode 的细条观感一致。图形界面不走 margin，仍由上面的 fringe
;; 位图负责，因此两边互不影响。
;; 可调(由细到粗)：▏ ▎ ▍ ▌ ▋ ▊ ▉ █
(defconst my/vc-gutter-margin-block-char "▌"
  "终端里 diff-hl 用的色块字符。可用 \"▎\"(更细) / \"▉\"(更粗)。")
(defun my/vc-gutter-margin-apply-h ()
  "把 diff-hl 的 margin 符号与 face 设成彩色竖条。幂等，不刷新 buffer。"
  ;; `diff-hl-margin-*' 这些 face 定义在 diff-hl-margin.el 里，而该文件是按需
  ;; autoload 的。必须先加载，否则下面的 `facep' 全为假，颜色设不上去。
  (require 'diff-hl-margin nil t)
  (setq diff-hl-margin-symbols-alist
        `((insert . ,my/vc-gutter-margin-block-char)
          (delete . ,my/vc-gutter-margin-block-char)
          (change . ,my/vc-gutter-margin-block-char)
          (unknown . " ") (ignored . " ")
          (reference . ,my/vc-gutter-margin-block-char))
        ;; `diff-hl-margin-symbols-alist' 换成 setq 时不会触发它的 :set，
        ;; 必须手动清掉这份缓存，否则仍会画旧的 +/-。
        diff-hl-margin-spec-cache nil)
  (dolist (c '((diff-hl-margin-change           . "#e0af68")
               (diff-hl-margin-insert           . "#9ece6a")
               (diff-hl-margin-delete           . "#f7768e")
               (diff-hl-margin-reference-change . "#e0af68")
               (diff-hl-margin-reference-insert . "#9ece6a")
               (diff-hl-margin-reference-delete . "#f7768e")))
    (when (facep (car c))
      ;; 用块字符本身占的宽度画条，所以只要前景色；背景必须显式清掉，
      ;; 否则切换过来时还会残留整格色带。
      (set-face-attribute (car c) nil
                          :foreground (cdr c)
                          :background nil))))

(defun my/vc-gutter-margin-setup-h ()
  "在当前 buffer 里确保终端 margin 竖条已就位，并立即算一次 diff。
挂在 `diff-hl-mode-hook' 上，所以不论用 recentf、find-file、dired 还是别的方式
打开文件，只要 diff-hl 启用就会走到这里，不会出现\"有时没有竖条\"。"
  (my/vc-gutter-margin-apply-h)
  (when (and (not (display-graphic-p))
             buffer-file-name
             ;; 远程文件不同步跑 git，否则打开文件会卡在 TRAMP 上。
             (not (file-remote-p buffer-file-name)))
    ;; `diff-hl-update-async' 的线程方式偶尔会漏刷新；打开文件时同步算一次，
    ;; 保证竖条立刻出现。
    (let ((diff-hl-update-async nil))
      (ignore-errors (diff-hl-update)))))

(defun my/vc-gutter-margin-blocks-h ()
  "手动刷新：重设符号与 face，并重算所有已开启 diff-hl 的 buffer。"
  (interactive)
  (my/vc-gutter-margin-apply-h)
  (when (not (display-graphic-p))
    (let ((width-var (intern (format "%s-margin-width" diff-hl-side))))
      (dolist (buf (buffer-list))
        (with-current-buffer buf
          (when (bound-and-true-p diff-hl-mode)
            (set (make-local-variable width-var) 1)
            (ignore-errors (diff-hl-update))
            (dolist (win (get-buffer-window-list buf nil t))
              (set-window-buffer win buf))))))))

;; 换主题会重设 face，所以挂在主题钩子上(不刷新 buffer，避免每次切主题都重算)。
;; 新 buffer 则统一由 `diff-hl-mode-hook' 处理，与打开方式无关。
(add-hook 'doom-load-theme-hook #'my/vc-gutter-margin-apply-h)
(after! diff-hl
  (my/vc-gutter-margin-apply-h)
  (unless (display-graphic-p)
    (setq diff-hl-update-async nil))
  (add-hook 'diff-hl-mode-hook #'my/vc-gutter-margin-setup-h))
(after! diff-hl-margin
  (my/vc-gutter-margin-apply-h)
  (add-hook 'diff-hl-mode-hook #'my/vc-gutter-margin-setup-h))
