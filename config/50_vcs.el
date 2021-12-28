;;; .emacs --- My emacs git config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


(use-package magit
  :defer
  :bind (("C-x g" . magit-status)))


(use-package libgit
  :defer)


(use-package magit-libgit
  :defer
  :after (magit libgit)
  :config (libgit-load))


(use-package git-gutter
  :defer
  :config (global-git-gutter-mode))


(use-package magit-filenotify
  :commands (magit-filenotify-mode)
  :hook (magit-status-mode . magit-filenotify-mode))


(use-package git-timemachine
  :defer)


(use-package forge
  :defer
  :after magit)


;;; 50_vcs.el ends here
