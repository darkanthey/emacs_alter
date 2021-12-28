;;; .emacs --- My emacs project specific config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


(use-package fzf)


(use-package projectile
  :demand
  :delight
  :bind ("C-c p" . projectile-command-map)
  :init (projectile-mode)
  :config
  (setq projectile-completion-system 'ivy)
  (setq projectile-enable-caching t)
  (setq projectile-switch-project-action #'magit-status)
  (setq projectile-globally-ignored-files
        (append '("*.txt" "*.o" "*.so" "*.csv" "*.tsv" "*~" "*.orig" "*#")
                projectile-globally-ignored-files)))


(use-package counsel
  :demand
  :delight
  :init (counsel-mode)
  :bind (("M-x" . counsel-M-x)
         ("M-y" . counsel-yank-pop)
         ("C-x f" . counsel-find-file)
	     ("C-c a" . counsel-ag)
	     ("C-c r" . counsel-recentf)
         ("C-c v" . counsel-switch-buffer-other-window)
         ("C-c h" . counsel-command-history)
         :map ivy-minibuffer-map
         ("C-r" . counsel-minibuffer-history)))


(use-package counsel-projectile
  :bind ("C-c f" . counsel-projectile)
  :init (counsel-projectile-mode))


(use-package ivy
  :demand
  :delight
  :custom
  (ivy-height 30)
  (ivy-use-virtual-buffers)
  (ivy-use-selectable-prompt)
  :config (ivy-mode)
  :bind (("C-c C-r" . ivy-resume)
         ("C-x b" . ivy-switch-buffer)
         ("C-c s" . swiper-thing-at-point)
         ("C-s" . swiper)))


(use-package ivy-prescient
  :after (ivy prescient)
  :config (ivy-prescient-mode))


(use-package ivy-rich
  :after (ivy counsel)
  :init (setq ivy-rich-path-style 'abbrev)
  :config (ivy-rich-mode))


(use-package prescient
  :config (prescient-persist-mode))


(use-package ivy-todo
  :bind ("C-c t" . ivy-todo)
  :commands ivy-todo
  :config (setq ivy-todo-default-tags '("PROJECT")))


(use-package lsp-ivy
  :commands lsp-ivy-workspace-symbol)


(use-package company
  :demand
  :delight
  :init (global-company-mode)
  :config
  ;; set default `company-backends'
  (setq company-backends
        '((company-files          ; files & directory
           company-keywords       ; keywords
           company-capf)          ; completion-at-point-functions
          (company-abbrev company-dabbrev)))


  (use-package company-statistics
    :init (company-statistics-mode))


  (use-package company-web)


  (use-package company-try-hard
    :bind (("C-<tab>" . company-try-hard)
           :map company-active-map
           ("C-<tab>" . company-try-hard)))


  (use-package company-quickhelp
    :config (company-quickhelp-mode))
)


;;; 20_project.el ends here
