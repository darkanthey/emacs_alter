;;; .emacs --- My emacs python config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:



(use-package django-mode
  :disabled
  :mode (("\\.djhtml$" . django-html-mode)))


(use-package python
  :defer
  :config
  (setq-default tab-width 4)

  ;; LSP python specific
  (use-package dap-python
    :straight nil
    :custom
    (python-shell-interpreter "python") ;; Required if "python" is not python 3.
    (dap-python-executable "python")    ;; Same as above.
    (dap-python-debugger 'debugpy)
    :config
    (require 'dap-python)))


  (use-package lsp-pyright
    :after lsp-mode)


  (use-package py-pyment
    :defer
    :straight (:host github :repo "humitos/py-cmd-buffer.el")
    :bind ("C-c d" . py-pyment-buffer)
    :config (setq py-pyment-options '("--output=google")))
)


(use-package blacken
  :defer
  :hook (python-mode . blacken-mode))


(use-package poetry
  :defer
  :after python-mode)


(use-package buftra
  :defer
  :after python-mode
  :straight (:host github :repo "humitos/buftra.el"))


(use-package py-isort
  :defer
  :straight (:host github :repo "humitos/py-cmd-buffer.el")
  :hook (python-mode . py-isort-enable-on-save)
  :config (setq py-isort-options '("-l=100" "--profile=black")))


(use-package py-autoflake
  :defer
  :straight (:host github :repo "humitos/py-cmd-buffer.el")
  :hook (python-mode . py-autoflake-enable-on-save)
  :config (setq py-autoflake-options '("--expand-star-imports")))


(use-package py-docformatter
  :defer
  :straight (:host github :repo "humitos/py-cmd-buffer.el")
  :hook (python-mode . py-docformatter-enable-on-save)
  :config (setq py-docformatter-options '("--wrap-summaries=120" "--pre-summary-newline")))


(use-package python-docstring
  :defer
  :hook (python-mode . python-docstring-mode))


;;; 40_python.el ends here
