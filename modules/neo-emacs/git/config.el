(use-package! magit-delta
  :hook (magit-mode . magit-delta-mode))

(after! magit
  (setq magit-display-buffer-function
        #'magit-display-buffer-same-window-except-diff-v1))

;; Magit 的 `s'（stage）被 evil-snipe 抢走。
;; `evil-snipe-disabled-modes' 里虽然列了 magit-mode，但 evil-snipe 的辅助键位图
;; 仍会进入 `evil-mode-map-alist'，并在 Evil 的按键查找里排在 Magit 的 section
;; keymap 之前，导致 `s' 变成 `evil-snipe-s'。每次 Evil 重建键位图后，把这些
;; 条目从 Magit buffer 中剔除，让 Magit 自己的上下文相关绑定重新生效。
(after! evil
  (defun my/magit-strip-evil-snipe-keys (&rest _)
    "Drop evil-snipe's auxiliary `s' keymap from Magit buffers."
    (when (derived-mode-p 'magit-mode)
      (setq evil-mode-map-alist
            (cl-remove-if (lambda (entry)
                            (and (eq (car entry) 'evil-snipe-mode)
                                 (keymapp (cdr entry))
                                 (eq (lookup-key (cdr entry) "s") 'evil-snipe-s)))
                          evil-mode-map-alist))))

  (unless (advice-member-p #'my/magit-strip-evil-snipe-keys
                           'evil-normalize-keymaps)
    (advice-add 'evil-normalize-keymaps :after
                #'my/magit-strip-evil-snipe-keys)))

;; (after! persp-mode
;;   (persp-def-buffer-save/load
;;    :tag-symbol 'def-indirect-buffer
;;    :predicate #'buffer-base-buffer
;;    :save-function (lambda (buf tag vars)
;;                     (list tag (buffer-name buf) vars
;;                           (buffer-name (buffer-base-buffer buf))))
;;    :load-function (lambda (savelist &rest _rest)
;;                     (cl-destructuring-bind (buf-name _vars base-buf-name &rest _)
;;                         (cdr savelist)
;;                       (push (cons buf-name base-buf-name)
;;                             +workspaces--indirect-buffers-to-restore)
;;                       nil))))
