;;; .emacs --- My emacs git config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


(use-package magit
  :defer
  :bind (("C-x g" . magit-status)))


;; Changed-lines markers in the fringe (replaces git-gutter); refreshes
;; after magit operations and shows changes in dired too.
(use-package diff-hl
  :demand
  :hook ((magit-pre-refresh . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh)
         (dired-mode . diff-hl-dired-mode))
  :config
  (global-diff-hl-mode)
  (diff-hl-flydiff-mode))


(use-package magit-filenotify
  :commands (magit-filenotify-mode)
  :hook (magit-status-mode . magit-filenotify-mode))


(use-package git-timemachine
  :defer)


(use-package forge
  :defer
  :after magit)


;;; 50_vcs.el ends here
