;;; .emacs --- My emacs rust config -*- lexical-binding: t; -*-
;;; Commentary:
;; Built-in rust-ts-mode + rust-analyzer through lsp-mode, cargo.el for
;; cargo commands.  LSP itself is started from 30_base_prog.el
;; (rust-ts-mode . lsp); formatting on save goes through rust-analyzer,
;; which calls rustfmt (`my/lsp-format-on-save').
;;; Code:

(use-package rust-ts-mode
  :straight nil                         ; built into Emacs
  :mode ("\\.rs\\'" . rust-ts-mode)
  :bind
  (:map rust-ts-mode-map
    ("C-c i a" . treesit-beginning-of-defun)
    ("C-c i e" . treesit-end-of-defun)
    ("RET"     . reindent-then-newline-and-indent)
    ("M-RET"   . newline)
   )
)

(with-eval-after-load 'lsp-rust
  ;; Run clippy instead of `cargo check' on save: same speed, more lints.
  (setq lsp-rust-analyzer-cargo-watch-command "clippy"))

;; cargo.el: `cargo-minor-mode' puts all cargo commands under C-c C-c
;; (C-c C-c C-b build, C-c C-c C-r run, C-c C-c C-t test, C-c C-c C-k check,
;; C-c C-c C-a add, ...).  The test keys mirror Go's (41_go.el).
(use-package cargo
  :after rust-ts-mode
  :delight cargo-minor-mode
  :hook (rust-ts-mode . cargo-minor-mode)
  :bind
  (:map rust-ts-mode-map
    ("C-c b n" . cargo-process-current-test)
    ("C-c b f" . cargo-process-current-file-tests)
    ("C-c b r" . cargo-process-run)
    )
)

;;; 42_rust.el ends here
