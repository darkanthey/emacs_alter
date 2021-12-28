;;; .emacs --- My emacs shell config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; Use bash.. zsh causes slowness in projectile: https://github.com/syl20bnr/spacemacs/issues/4207
;; Also elpy bug: https://github.com/jorgenschaefer/elpy/issues/1001
;; (setq shell-file-name "/bin/bash")


(use-package vterm
  :defer)


(use-package vterm-toggle
  :bind (("C-c d" . vterm-toggle)
         ("C-c n" . vterm-toggle-forward)))


(use-package direnv
  :config (direnv-mode))


(use-package exec-path-from-shell
  :disabled
  :if macosx-p
  :config (exec-path-from-shell-initialize))


(use-package sudo-edit
  :defer)


(use-package sh-mode
  :straight nil
  :mode (("bashrc$" . sh-mode)
         ("bash_profile$" . sh-mode)
         ("bash_aliases$" . sh-mode)
         ("bash_local$" . sh-mode)
         ("bash_completion$" . sh-mode)
         ("\\.zsh" . sh-mode)
         ("runcoms/[a-zA-Z]+$" . sh-mode)))


(use-package tramp
  :defer
  :config
  (setq tramp-default-method "ssh")
  (with-eval-after-load 'tramp '(setenv "SHELL" "/bin/bash")))


;;; 00_shell.el ends here
