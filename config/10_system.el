;;; .emacs --- My emacs system config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; Show filename in title
(setq frame-title-format
      (list (format "%s %%S: %%j " (system-name))
        '(buffer-file-name "%f" (dired-directory dired-directory "%b"))))


(use-package writegood-mode
  :bind ("C-x C-g" . writegood-mode)
  :config (add-to-list 'writegood-weasel-words "actionable"))


(use-package midnight
  :straight nil
  :config (midnight-mode))


(use-package markdown-mode
  :defer
  :commands (markdown-mode gfm-mode)
  :mode (("README\\.md\\'" . gfm-mode)
         ("\\.gfm\\'" . gfm-mode)
         ("\\.md\\'" . markdown-mode)
         ("\\.apib\\'" . markdown-mode)  ; Apiary
         ("\\.markdown\\'" . markdown-mode)))


(use-package conf-mode
  :mode (("\\.conf\\'" . conf-mode)
         ("\\.cfg\\'" . conf-mode)
         ("\\.ssh/config\\'" . conf-mode)
         ("\\.ini\\'" . conf-mode))
  ;; Other dotfiles ending in "rc" (.npmrc, .curlrc...).  Appended, so
  ;; specific rules (sh-mode for .bashrc/.zshrc) still win.
  :init (add-to-list 'auto-mode-alist '("/\\.[^/]*rc\\'" . conf-mode) t))


(use-package daemons
  :defer
  :commands daemons)


(use-package docker
  :defer)


(use-package terraform-mode
  :defer
  :hook (terraform-mode . terraform-format-on-save-mode))


(use-package files
  :straight nil
  ;; Backups: see `backup-directory-alist' in init.el (kept, versioned).
  :custom
  (auto-save-file-name-transforms
   `((".*" ,temporary-file-directory t))))


(use-package dired-filter
  :defer
  :config (define-key dired-mode-map (kbd "C-x c") dired-filter-map))


(use-package dired-subtree
  :defer)


;;; 10_system.el ends here
