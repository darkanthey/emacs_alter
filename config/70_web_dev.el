;;; .emacs --- My emacs web config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


(use-package vmd-mode
  :straight (:host github :repo "aiguofer/vmd-mode")
  :commands (vmd-mode))


(use-package web-completion-data
  :defer)


(use-package typescript-mode
  :mode "\\.ts\\'")


(use-package rjsx-mode
  :defer)


(use-package js2-mode
  :mode "\\.js\\'"
  :interpreter "node"
  :config
  (use-package js2-refactor
    :config (js2r-add-keybindings-with-prefix "C-c C-m")
    :hook (js2-mode . js2-refactor-mode))


  (use-package js-doc
    :bind (:map js2-mode-map
                ("C-c d" . js-doc-insert-function-doc)
                ("@" . js-doc-insert-tag))
    :commands (js-doc-insert-function-doc js-doc-insert-tag))
)


(use-package web-beautify
  :bind (:map web-mode-map
         ("C-c b" . web-beautify-html)
         :map js2-mode-map
         ("C-c b" . web-beautify-js)))


(use-package prettier-js
  :hook ((json-mode js2-mode rjsx-mode inferior-js-mode typescript-mode css-mode) . prettier-js-mode))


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
  :hook (web-mode . setup-web-mode)
  :config
  (setq web-mode-markup-indent-offset 2)
  (setq web-mode-engines-alist
        '(("django"    . "textmyjournal.*\\.html")
          ("ctemplate"  . "\\.template")
          ("angular"  . "tunecakes.*\\.ejs"))
        )
  (defun setup-web-mode ()
    (make-local-variable 'company-backends)
    (add-to-list 'company-backends
                 '(company-yasnippet))
    (add-hook 'before-save-hook 'web-beautify-html-buffer t t)
    )
  )


(use-package tide
  :defer
  :hook ((js2-mode inferior-js-mode typescript-mode) . setup-tide-mode)
  :config
  (defun setup-tide-mode ()
    "Set up Tide mode."
    (interactive)
    (tide-setup)
    (eldoc-mode +1)
    (tide-hl-identifier-mode +1)
    (add-to-list (make-local-variable 'company-backends)
		 '(company-tide company-yasnippet)))


  (setq company-tooltip-align-annotations t)

  ;; Enable JavaScript completion between <script>...</script> etc.
  (defadvice company-tide (before web-mode-set-up-ac-sources activate)
    "Set `tide-mode' based on current language before running `company-tide'."
    (if (equal major-mode 'web-mode)
        (let ((web-mode-cur-language (web-mode-language-at-pos)))
          (if (or (string= web-mode-cur-language "javascript")
                  (string= web-mode-cur-language "jsx"))
              (unless tide-mode (tide-mode))
            (if tide-mode (tide-mode -1))))))


  )


(use-package cc-mode
  :hook ((c-initialization . make-CR-do-indent)
         (c-mode-common . c-mode-common-hook))
  :config
  (defun make-CR-do-indent ()
    (define-key c-mode-base-map "\C-m" 'c-context-line-break))


  (defun c-mode-common-hook ()
    (c-toggle-auto-hungry-state 1))
  )


;;; 70_web_dev.el ends here
