;;; .emacs --- My emacs shell config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; GUI Emacs on macOS starts with a minimal PATH (and the login shell is
;; nushell, so exec-path-from-shell is off).  Prepend our dirs so they win
;; over /usr/bin; `~' is expanded because subprocesses don't expand it.
;; ~/.local/share/go/bin is GOBIN: gopls, gomodifytags (`go install').
;; ~/.cargo/bin: rustup toolchain (cargo, rust-analyzer) on Linux.
(dolist (dir (reverse '("~/.local/bin" "~/.local/share/go/bin" "~/.cargo/bin"
                        "/opt/homebrew/bin" "/usr/local/bin")))
  (let ((dir (expand-file-name dir)))
    (setq exec-path (cons dir (delete dir exec-path)))
    (setenv "PATH" (string-join
                    (cons dir (delete dir (split-string (or (getenv "PATH") "")
                                                        path-separator t)))
                    path-separator))))


;; Native module is built by hand (see README), link it into the build dir.
(use-package vterm
  :straight (:files (:defaults "vterm-module.so"))
  :defer)


(use-package multi-vterm
  :defer)


(use-package vterm-toggle
  :bind (("C-x z" . vterm-toggle)))


(use-package eshell-toggle
  :custom
  (eshell-toggle-size-fraction 3)
  (eshell-toggle-use-projectile-root t)
  (eshell-toggle-run-command nil)
  :bind (("C-x e" . eshell-toggle)))


(use-package envrc
  :delight
  :config (envrc-global-mode))


(use-package sh-mode
  :straight nil
  :mode (("bashrc$" . sh-mode)
         ("bash_profile$" . sh-mode)
         ("bash_aliases$" . sh-mode)
         ("bash_local$" . sh-mode)
         ("bash_completion$" . sh-mode)
         ("\\.zsh" . sh-mode)
         ("runcoms/[a-zA-Z]+$" . sh-mode)))


;;; 00_shell.el ends here
