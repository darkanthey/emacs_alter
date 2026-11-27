;;; .emacs --- My emacs web config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; JS / TS / CSS / JSON open in the built-in tree-sitter modes
;; (js-ts-mode, typescript-ts-mode, tsx-ts-mode, css-ts-mode, json-ts-mode)
;; via treesit-auto; LSP hooks are on their *-base-mode parents.


(use-package js-doc
  :after js
  :bind (:map js-base-mode-map
              ("C-c D" . js-doc-insert-function-doc) ; C-c d is lsp-ui-doc
              ("@" . js-doc-insert-tag))
  :commands (js-doc-insert-function-doc js-doc-insert-tag))


;; Async format-on-save (replaces prettier-js + web-beautify).  Only the web
;; modes here: Python and Go are formatted by their LSP servers (ruff, gopls).
;; Needs prettier: npm i -g prettier
(use-package apheleia
  :delight
  :hook ((js-base-mode typescript-ts-base-mode css-base-mode
          json-ts-mode web-mode) . apheleia-mode))


(use-package web-mode
  :mode (("\\.tpl" . web-mode)
         ("\\.php" . web-mode)
         ("\\.[agj]sp" . web-mode)
         ("\\.as[cp]x" . web-mode)
         ("\\.erb" . web-mode)
         ("\\.mustache" . web-mode)
         ("\\.ejs" . web-mode)
         ("\\.html?$" . web-mode)
         ("\\.template?" . web-mode))
  :custom
  (web-mode-markup-indent-offset 2))


;; JS/TS go through lsp-mode (hooks in 30_base_prog.el), so tide is gone.
;; Server: npm i -g typescript typescript-language-server


(use-package cc-mode
  :hook ((c-initialization . make-CR-do-indent)
         (c-mode-common . c-mode-common-hook))
  :config
  (defun make-CR-do-indent ()
    (define-key c-mode-base-map "\C-m" 'c-context-line-break))


  (defun c-mode-common-hook ()
    (c-toggle-auto-hungry-state 1)))


;;; 70_web_dev.el ends here
