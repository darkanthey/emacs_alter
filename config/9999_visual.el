;;; .emacs --- My emacs ui config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; Theme
(use-package modus-themes
  :defer
  :init (load-theme 'modus-vivendi t))


;; Mode line: LSP/flycheck status, git branch, Python venv, nerd-icons.
(use-package doom-modeline
  :demand
  :custom
  (doom-modeline-height 28)
  (doom-modeline-buffer-file-name-style 'relative-from-project)
  (doom-modeline-env-version t)
  :init (doom-modeline-mode 1))


;; optional if you want which-key integration
(use-package which-key
  :straight nil                         ; built into Emacs 30+
  :delight
  :config (which-key-mode))


(use-package rainbow-delimiters
  :delight
  :hook (prog-mode . rainbow-delimiters-mode))


(use-package rainbow-mode
  :delight
  :hook (prog-mode . rainbow-mode))


;; Built-in line numbers (replaces obsolete linum + linum-off).
(use-package display-line-numbers
  :straight nil
  :hook ((prog-mode text-mode conf-mode) . display-line-numbers-mode)
  :init
  (defun my-large-file-lighten ()
    "For files over 1 MB, turn off line numbers and font-lock."
    (when (> (buffer-size) (* 1024 1024))
      (display-line-numbers-mode -1)
      (font-lock-mode -1)))
  ;; Must run after the mode hooks above, so use `after-change-major-mode-hook'.
  (add-hook 'after-change-major-mode-hook #'my-large-file-lighten))


(use-package ibuffer
  :bind (([remap list-buffers] . ibuffer))
  :hook (ibuffer . (lambda ()
                     (ibuffer-auto-mode 1)
                     (ibuffer-projectile-set-filter-groups)))
  :custom
  (ibuffer-default-sorting-mode 'alphabetic)
  (ibuffer-show-empty-filter-groups nil)
  (ibuffer-expert t))


(use-package ibuffer-projectile
  :after ibuffer)


(use-package popper
  :bind (("M-'"   . popper-toggle-latest)
         ("C-M-'" . popper-toggle-type))
  :custom
  (popper-display-function #'display-buffer-pop-up-window)
  (popper-reference-buffers
   '("\\*Telega Root\\*"
     telega-root-mode
     telega-chat-mode))
  :init
  (popper-mode t))


;; Icons come straight from the Nerd Font already in use (Hack Nerd Font),
;; so no extra icon fonts are needed and they work in a terminal too.
(use-package nerd-icons
  :custom (nerd-icons-font-family "Hack Nerd Font"))


(use-package nerd-icons-dired
  :delight
  :hook (dired-mode . nerd-icons-dired-mode))



;;; 9999_visual.el ends here
