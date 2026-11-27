;;; early-init.el --- Loaded before init.el and the GUI -*- lexical-binding: t; -*-
;;; Commentary:
;; Loaded from ~/.emacs.d/early-init.el.
;;; Code:

;; Packages come from straight.el; don't start package.el as well.
(setq package-enable-at-startup nil)

;; No GC during startup; gcmh (init.el) takes over once it loads.
(setq gc-cons-threshold most-positive-fixnum)

;;; early-init.el ends here
