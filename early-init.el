;;; early-init.el --- Loaded before init.el and the GUI -*- lexical-binding: t; -*-
;;; Commentary:
;; Loaded from ~/.emacs.d/early-init.el.
;;; Code:

;; Packages come from straight.el; don't start package.el as well.
(setq package-enable-at-startup nil)

;; lsp-mode with plists instead of hash tables: faster, and required by
;; emacs-lsp-booster.  Read when lsp-mode is compiled, so after changing
;; it rebuild lsp-mode and its dependents (see 30_base_prog.el).
(setenv "LSP_USE_PLISTS" "true")

;; No GC during startup; gcmh (init.el) takes over once it loads.
(setq gc-cons-threshold most-positive-fixnum)

;;; early-init.el ends here
