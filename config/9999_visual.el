;;; .emacs --- My emacs ui config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; Themes
(use-package tango-dark
  :straight nil
  :defer
  :init (load-theme 'tango-dark t))


(use-package jbeans-theme
  :disabled
  :defer
  :init (load-theme 'jbeans t))


(use-package powerline
  :config (powerline-center-theme))


;; --- End Themes ---


;; optional if you want which-key integration
(use-package which-key
  :delight
  :config (which-key-mode))


(use-package rainbow-delimiters
  :delight
  :config
  (show-paren-mode)
  (electric-pair-mode)
  :hook (prog-mode . rainbow-delimiters-mode))


(use-package rainbow-mode
  :delight
  :config (setq rainbow-x-colors nil)
  :hook (prog-mode . rainbow-mode))


(use-package linum-off
  :hook (find-file . my-find-file-check-make-large-file-read-only-hook)
  :config
  (global-linum-mode)

  (defun my-find-file-check-make-large-file-read-only-hook ()
    "If a file is over a given size, turn off nlinum and font-lock-mode."
    (if (> (buffer-size) (* 1024 1024))
        (progn (linum-mode -1)
               (font-lock-mode -1)))))


(use-package ibuffer
  :disabled
  :bind (([remap list-buffers] . ibuffer))
  :config
  (setq ibuffer-expert t)
  (setq ibuffer-fontification-alist
        (append '((1 (eq major-mode 'python-mode) font-lock-string-face)
                  (1 (eq major-mode 'fundamental-mode) green-face)
                  (1 (member major-mode '(shell-mode sh-mode shell-script-mode))
                     font-lock-function-name-face))
                ibuffer-fontification-alist))
  (setq ibuffer-saved-filter-groups
    '(("home"
       ("Python" (mode . python-mode))
       ("Haskell" (mode . haskell-mode))
       ("ELisp" (mode . emacs-lisp-mode))
       ("Org" (or (mode . org-mode)
                  (filename . "OrgMode")))
       ("Web Dev" (or (mode . html-mode)
                      (mode . css-mode)
                      (mode . js2-mode)
                      (mode . web-mode)
                      (mode . ng2-mode)
                      (mode . jinja2-mode)))
       ("Magit" (name . "\magit"))
       ("Dired" (mode . dired-mode))
       ("Email" (or (mode . notmuch-hello-mode)
                    (mode . notmuch-show-mode)
                    (mode . notmuch-search-mode)))
       ("Telega" (or (mode . telega-root-mode)
                     (mode . telega-chat-mode)))
       ("IRC" (mode . rcirc))
       ("Help" (or (name . "\*Help\*")
                   (name . "\*Apropos\*")
                   (name . "\*info\*"))))))


     (add-hook 'ibuffer-mode-hook
       '(lambda () (ibuffer-switch-to-saved-filter-groups "home")))
     (setq ibuffer-show-empty-filter-groups nil)
     (setq ibuffer-expert t)
     (add-hook 'ibuffer-mode-hook
       '(lambda ()
         (ibuffer-auto-mode 1)
         (ibuffer-switch-to-saved-filter-groups "home")))
  )


(use-package bufler
  :after ivy
  :bind (([remap list-buffers] . bufler-list)
	 ("C-M-j" . bufler-switch-buffer)
         ("C-M-k" . bufler-workspace-frame-set)))
  ;; :config
  ;; (bufler-defgroups
  ;;   (group
  ;;    ;; Subgroup collecting all named workspaces.
  ;;    (auto-workspace))
  ;;   (group
  ;;    (group-or "Chat"
  ;; 	       (mode-match "Telega" (rx bos "telega-root-mode"))
  ;; 	       (mode-match "Telega" (rx bos "telega-chat-mode"))))
  ;;   (group
  ;;    ;; Subgroup collecting all `help-mode' and `info-mode' buffers.
  ;;    (group-or "*Help/Info*"
  ;;              (mode-match "*Help*" (rx bos "help-"))
  ;;              (mode-match "*Info*" (rx bos "info-"))))
  ;;   (group
  ;;    ;; Subgroup collecting all special buffers (i.e. ones that are not
  ;;    ;; file-backed), except `magit-status-mode' buffers (which are allowed to fall
  ;;    ;; through to other groups, so they end up grouped with their project buffers).
  ;;    (group-and "*Special*"
  ;; 		(lambda (buffer)
  ;;                 (unless (or (funcall (mode-match "Magit" (rx bos "magit-status")) buffer)
  ;;                             (funcall (mode-match "Dired" (rx bos "dired")) buffer)
  ;;                             (funcall (auto-file) buffer))
  ;;                   "*Special*")))
  ;;    (group
  ;;     ;; Subgroup collecting these "special special" buffers
  ;;     ;; separately for convenience.
  ;;     (name-match "**Special**"
  ;;                 (rx bos "*" (or "Messages" "Warnings" "scratch" "Backtrace") "*")))
  ;;    (group
  ;;     ;; Subgroup collecting all other Magit buffers, grouped by directory.
  ;;     (mode-match "*Magit* (non-status)" (rx bos (or "magit" "forge") "-"))
  ;;     (auto-directory))
  ;;    ;; Remaining special buffers are grouped automatically by mode.
  ;;    (auto-mode))
  ;;   (group
  ;;    ;; Subgroup collecting buffers in a projectile project.
  ;;    (auto-projectile))
  ;;   (group
  ;;    ;; Subgroup collecting buffers in a version-control project,
  ;;    ;; grouping them by directory.
  ;;    (auto-project))
  ;;   ;; Group remaining buffers by directory, then major mode.
  ;;   (auto-directory)
  ;;   (auto-mode)))

;;; 9999_visual.el ends here
