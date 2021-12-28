;;; .emacs --- My emacs prog-mode config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; (add-hook 'prog-mode-hook
;;           (lambda ()
;;             (add-hook 'before-save-hook
;;                       #'delete-trailing-whitespace)))


(setq-default python-indent 4
              js-indent-level 2
              css-indent-offset 2
              sh-basic-offset 2
              indent-tabs-mode nil)


(use-package whitespace
  :straight nil
  :custom ((whitespace-style '(face trailing))
           (backward-delete-char-untabify-method 'hungry)
           (tab-always-indent 'complete))
  :hook ((prog-mode . whitespace-mode)
         (text-mode . whitespace-mode)))


(use-package simple
  :straight nil
  :delight visual-line-mode
  :hook (prog-mode . visual-line-mode)
  :init (global-visual-line-mode))


;; LSP base
(use-package lsp-mode
  :init (setq lsp-keymap-prefix "C-c l")
  :bind (("C-c C-l" . lsp)
         ("C-c C-c" . lsp-execute-code-action))
  :config
  (setq lsp-log-io nil)
  (setq lsp-enable-folding nil)
  (setq lsp-restart 'auto-restart)
  :hook ((python-mode . lsp)
         (js-mode . lsp)
         (typescript-mode . lsp)
         (css-mode . lsp)
         (lsp-mode . lsp-enable-which-key-integration)
         (lsp-mode . lsp-diagnostics-modeline-mode)
         (lsp-after-open . lsp-enable-imenu)))


(use-package lsp-ui
  :after lsp-mode
  :commands lsp-ui-mode
  :hook (lsp-mode . lsp-ui-mode))


(use-package consult-lsp
  :defer
  :after lsp-mode)


(use-package lsp-ivy
  :defer
  :after lsp-mode)


;; optionally if you want to use debugger
(use-package dap-mode
  :defer
  :commands dap-debug
  :config
  (setq dap-ui-mode t)
  (setq dap-tooltip-mode t)
  (setq dap-ui-controls-mode t))


;; Emacs Lisp package linter
(use-package package-lint
  :defer)


(use-package flycheck
  :demand
  :hook (prog-mode . global-flycheck-mode)
  :config
    (add-to-list 'flycheck-checkers 'proselint)
    (setq-default flycheck-highlighting-mode 'lines)
    ;; Define fringe indicator / warning levels
    (define-fringe-bitmap 'flycheck-fringe-bitmap-ball
      (vector #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00011100
              #b00111110
              #b00111110
              #b00111110
              #b00011100
              #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00000000))
    (flycheck-define-error-level 'error
      :severity 2
      :overlay-category 'flycheck-error-overlay
      :fringe-bitmap 'flycheck-fringe-bitmap-ball
      :fringe-face 'flycheck-fringe-error)
    (flycheck-define-error-level 'warning
      :severity 1
      :overlay-category 'flycheck-warning-overlay
      :fringe-bitmap 'flycheck-fringe-bitmap-ball
      :fringe-face 'flycheck-fringe-warning)
    (flycheck-define-error-level 'info
      :severity 0
      :overlay-category 'flycheck-info-overlay
      :fringe-bitmap 'flycheck-fringe-bitmap-ball
      :fringe-face 'flycheck-fringe-info))


(flycheck-define-checker proselint
  "A linter for prose."
  :command ("proselint" source-inplace)
  :error-patterns
  ((warning line-start (file-name) ":" line ":" column ": "
            (id (one-or-more (not (any " "))))
            (message (one-or-more not-newline)
                     (zero-or-more "\n" (any " ") (one-or-more not-newline)))
            line-end))
  :modes (text-mode markdown-mode gfm-mode org-mode))


(use-package flycheck-color-mode-line
  :after flycheck
  :hook (flycheck-mode . flycheck-color-mode-line-mode))


(use-package flycheck-tip
  :bind (("C-s-k" . error-tip-cycle-dwim)
         ("C-s-j" . error-tip-cycle-dwim-reverse)))


(use-package yasnippet
  :defer
  :delight yas-global-mode
  :hook (prog-mode . yas-global-mode)
  :bind (:map yas-minor-mode-map
              ("<tab>" . nil)
              ("TAB" . nil))
  :config
  (add-to-list 'yas-snippet-dirs "~/.emacs.d/snippets"))


(use-package yasnippet-snippets
  :defer
  :after yas-global-mode)


;;; 30_base_prog.el ends here
