;;; .emacs --- My emacs project specific config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; One sidebar: treemacs (lsp-mode integrates with it).
(use-package treemacs
  :bind (("C-c s" . treemacs)
         ("C-c S" . treemacs-select-window)))


(use-package treemacs-nerd-icons
  :after treemacs
  :config (treemacs-load-theme "nerd-icons"))


(use-package treesit-auto
  :custom
  (treesit-auto-install 'prompt)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode)
)


;; --- Minibuffer completion: vertico + orderless + marginalia + consult ---
(use-package vertico
  :demand
  :custom
  (vertico-count 30)
  (vertico-cycle t)
  :init (vertico-mode))


;; ivy-like file paths: DEL right after "/" goes up a directory,
;; otherwise deletes a char.
(use-package vertico-directory
  :straight nil                         ; ships with vertico
  :after vertico
  :bind (:map vertico-map
              ("DEL" . vertico-directory-delete-char)))


;; Remember minibuffer history; vertico sorts candidates by it.
(use-package savehist
  :straight nil
  :init (savehist-mode))


(use-package recentf
  :straight nil
  :init (recentf-mode))


;; Centered popup, like ivy-posframe.
(use-package vertico-posframe
  :after vertico
  :custom
  (vertico-posframe-poshandler #'posframe-poshandler-frame-center)
  (vertico-posframe-parameters '((left-fringe . 8) (right-fringe . 8)))
  ;; Popup everywhere except search commands whose live preview needs the
  ;; buffer visible: those show results in a right side panel (40% width),
  ;; so the code keeps its full height.
  ;; Don't enable `vertico-posframe-mode' globally: multiform toggles it.
  ;; If the popup is hijacked, see `share-child-frame' in 30_base_prog.el.
  (vertico-multiform-commands
   '(("\\`consult-\\(?:line\\|ripgrep\\|git-grep\\|grep\\|ag\\|imenu\\|outline\\)\\'"
      buffer
      (vertico-buffer-display-action
       . (display-buffer-in-side-window (side . right) (window-width . 0.4))))
     (t posframe)))
  :config (vertico-multiform-mode 1))


(use-package marginalia
  :demand
  :bind (:map minibuffer-local-map ("M-A" . marginalia-cycle))
  :init (marginalia-mode))


(use-package nerd-icons-completion
  :after marginalia
  :hook (marginalia-mode . nerd-icons-completion-marginalia-setup)
  :config (nerd-icons-completion-mode))


(use-package consult
  :bind (("C-s" . consult-line)
         ("C-x b" . consult-buffer)
         ("C-c v" . consult-buffer-other-window)
         ("M-y" . consult-yank-pop)
         ("C-c f" . consult-fd)
         ("C-c g" . projectile-find-file)
         ("C-c I" . consult-imenu)
         ("C-c j" . consult-git-grep)
         ("C-c L" . consult-locate)
         ("C-c o" . consult-outline)
         ("C-c r" . consult-ripgrep)
         ("C-c R" . consult-register)
         ("C-c q" . consult-recent-file)
         ("M-g g" . consult-goto-line))
  :custom
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref))


(use-package consult-ag
  :bind ("C-c a" . consult-ag))


(use-package consult-flycheck
  :bind ("C-c e" . consult-flycheck))


(use-package helpful
  :bind (([remap describe-function] . helpful-callable)
         ([remap describe-variable] . helpful-variable)
         ([remap describe-key] . helpful-key)
         ([remap describe-command] . helpful-command)))


(use-package projectile
  :demand
  :delight
  :bind (("C-c p" . projectile-command-map)
         ("C-x f" . projectile-find-file))
  :init (projectile-mode)
  :custom
  (projectile-completion-system 'default) ; i.e. vertico
  (projectile-enable-caching t)
  (projectile-switch-project-action #'magit-status)
  :config
  (add-to-list 'projectile-globally-ignored-directories ".direnv")
  (setq projectile-globally-ignored-files
        (append '("*.txt" "*.o" "*.so" "*.csv" "*.tsv" "*~" "*.orig" "*#")
                projectile-globally-ignored-files)))


(use-package consult-lsp
  :after lsp-mode
  :bind (:map lsp-mode-map
              ([remap xref-find-apropos] . consult-lsp-symbols)
              ("C-s-." . consult-lsp-diagnostics)))


(use-package embark
  :bind (("C-s-a" . embark-act)
         ("C-h B" . embark-bindings)
         :map minibuffer-local-map
         ("C-d" . embark-act)
         ("C-c C-e" . embark-export)))


(use-package embark-consult
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))


;; Edit search results in place: C-c r (ripgrep) -> C-c C-e (export to a
;; grep buffer) -> C-c C-p (edit) -> change lines -> C-c C-c (apply to files).
(use-package wgrep
  :custom (wgrep-auto-save-buffer t))


;; --- Corfu ---
(use-package corfu
  :hook ((prog-mode . corfu-mode)
         (shell-mode . corfu-mode)
         (eshell-mode . corfu-mode))
  :bind
  (:map corfu-map
        ("C-<tab>" . corfu-next)
        ([C-tab] . corfu-next)
        ("S-<tab>" . corfu-previous)
        ([backtab] . corfu-previous)
        ("M-m" . corfu-move-to-minibuffer))
  :custom
  (corfu-cycle t)                ;; Enable cycling for `corfu-next/previous'
  (corfu-auto nil)                 ;; Enable auto completion
  (corfu-preselect 'prompt)      ;; Always preselect the prompt
  (corfu-separator ?\s)          ;; Orderless field separator
  :config
  ;; Documentation popup next to the candidate.
  (require 'corfu-popupinfo)
  (corfu-popupinfo-mode 1)

  (defun corfu-move-to-minibuffer ()
    "Move the current Corfu completion into the minibuffer (consult)."
    (interactive)
    (pcase completion-in-region--data
      (`(,beg ,end ,table ,pred ,extras)
       (let ((completion-extra-properties extras)
             completion-cycle-threshold completion-cycling)
         (consult-completion-in-region beg end table pred))))))
  ;:init (global-corfu-mode))


(use-package cape
  :bind (("C-c x p" . completion-at-point) ;; capf
         ("C-c x d" . cape-dabbrev)        ;; or dabbrev-completion
         ("C-c x h" . cape-history)
         ("C-c x f" . cape-file)
         ("C-c x k" . cape-keyword)
         ("C-c x s" . cape-symbol)
         ("C-c x a" . cape-abbrev)
         ("C-c x l" . cape-line)
         ("C-c x w" . cape-dict)
         ("C-c x \\" . cape-tex))
  :init
  ;; Global fallbacks after the mode's own (LSP) completion: words from open
  ;; buffers and file paths.  The rest is on demand via the C-c x keys above.
  (add-hook 'completion-at-point-functions #'cape-dabbrev 90)
  (add-hook 'completion-at-point-functions #'cape-file 90))

(use-package dabbrev
  :bind (("M-/" . dabbrev-completion)
         ("C-M-/" . dabbrev-expand))
  :custom
  (dabbrev-ignored-buffer-regexps '("\\.\\(?:pdf\\|jpe?g\\|png\\)\\'")))


(use-package nerd-icons-corfu
  :after corfu
  :config (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))


(use-package orderless
  :demand
  :custom
  (orderless-component-separator #'orderless-escapable-split-on-space)
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))


(use-package org-notify
  :defer
  :after org
  :config
  (org-notify-add 'appt
                  '(:time "-1s" :period "20s" :duration 10
                          :actions (-message -ding))
                  '(:time "15m" :period "2m" :duration 100
                          :actions -notify)
                  '(:time "2h" :period "5m" :actions -message)
                  '(:time "3d" :actions -email)))


;;; 20_project.el ends here
