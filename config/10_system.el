;;; .emacs --- My emacs system config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; Show filename in title
(setq frame-title-format
      (list (format "%s %%S: %%j " (system-name))
        '(buffer-file-name "%f" (dired-directory dired-directory "%b"))))


(use-package writegood-mode
  :bind ("C-c g" . writegood-mode)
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
         ("\\.*rc\\'" . conf-mode)
         ("\\.ssh/config\\'" . conf-mode)
         ("\\.ini\\'" . conf-mode)))


(use-package daemons
  :defer
  :commands daemons)


(use-package systemd
  :defer)


(use-package files
  :straight nil
  :config
  (setq backup-directory-alist
        `((".*" . ,temporary-file-directory)))
  (setq auto-save-file-name-transforms
        `((".*" ,temporary-file-directory t))))


(use-package dired-hacks
  :defer)


;;; 10_system.el ends here
