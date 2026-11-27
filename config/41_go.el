;;; .emacs --- My emacs golang config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

;; LSP itself is started from 30_base_prog.el (go-ts-mode . lsp);
;; formatting on save goes through gopls (`my/lsp-format-on-save').
(use-package go-ts-mode
  :straight nil                         ; built into Emacs
  :mode ("\\.go\\'" . go-ts-mode)
  ;; uncomment to enable gopls http debug server
  ;; :custom (lsp-gopls-server-args '("-debug" "127.0.0.1:0"))
  :bind
  (:map go-ts-mode-map
    ("C-c i a" . treesit-beginning-of-defun)
    ("C-c i e" . treesit-end-of-defun)
    ("C-c i t" . go-ts-mode-test-function-at-point)
    ("C-c i f" . go-ts-mode-test-this-file)
    ("C-c i p" . go-ts-mode-test-this-package)
    ("RET"     . reindent-then-newline-and-indent)
    ("M-RET"   . newline)
   )
)

(use-package go-tag
  :after go-ts-mode
  :bind
  (:map go-ts-mode-map
    ("C-c i r" . go-tag-remove)
    ("C-c i i" . go-tag-add)
    )
)

(use-package gotest
  :after go-ts-mode
  :commands (go-test-current-file go-test-current-test)
  :bind
  (:map go-ts-mode-map
    ("C-c b n" . go-test-current-test)
    ("C-c b f" . go-test-current-file)
    )
)

(use-package flycheck-golangci-lint
  :hook (go-ts-mode . flycheck-golangci-lint-setup))

;;; 41_go.el ends here
