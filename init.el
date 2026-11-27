;;; .emacs --- My emacs config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(setq debug-on-error nil)

;; Font settings
(add-to-list 'default-frame-alist
             '(font . "Hack Nerd Font 24"))
(set-face-attribute 'mode-line nil :font "Hack Nerd Font 18")

(setq my-font-list
      '("Hack Nerd Font" "FantasqueSansMono Nerd Font" "GoMono Nerd Font" "Inconsolata LGC Nerd Font"
        "Iosevka Nerd Font" "Monofur Nerd Font" "Monoid Nerd Font" "mononoki Nerd Font"))

(defun my-set-frame-font (font-name size &optional frames)
  "Set font to one of the fonts from `my-font-list' Argument FRAMES has the same meaning as for `set-frame-font'"
  (interactive
   (list (completing-read "Font name: " my-font-list)
         (read-number "Font size: ")))
  (set-frame-font
   (format "%s:pixelsize=%d:antialias=true:autohint=true" font-name size)
   nil frames))

(global-set-key (kbd "C-c w") #'my-set-frame-font)


;; Native comp
(setq native-comp-speed 3)
(setq comp-async-report-warnings-errors nil)


(setq user-full-name "Andrew Grytsenko")
(setq user-mail-address (or (getenv "EMAIL") user-mail-address))


;; Move to top to fix package-selected-package
;; see https://github.com/jwiegley/use-package/issues/397
(setq user-init-file (or load-file-name (buffer-file-name)))
(setq custom-emacs-directory (file-name-directory user-init-file))
;; M-x customize settings survive restarts (kept out of the repo).
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror 'nomessage)


;; Use UTF8 everywhere, see https://thraxys.wordpress.com/2016/01/13/utf-8-in-emacs-everywhere-forever/
(setq locale-coding-system 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(set-selection-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)
(set-language-environment 'utf-8)
(prefer-coding-system 'utf-8)


;; Don't ask about killing process buffers on shutdown
;; https://emacs.stackexchange.com/questions/14509/kill-process-buffer-without-confirmation
(setq kill-buffer-query-functions (delq 'process-kill-buffer-query-function kill-buffer-query-functions))

(display-time)
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(electric-pair-mode 1)

(custom-set-variables
 '(initial-frame-alist (quote ((fullscreen . maximized)))))

(setq inhibit-startup-screen t)
(setq ring-bell-function 'ignore)
;; Allow typing y/n instead of yes/no
(setq use-short-answers t)

;; Load elp file first
(setq load-prefer-newer t)

;; enable up/down case region key shortcuts
(put 'downcase-region 'disabled nil)
(put 'upcase-region 'disabled nil)
(put 'scroll-left 'disabled nil)

;; Show real errors (e.g. a broken package config), hide plain warnings.
(setq warning-minimum-level :error)
;; Disabled: straight.el bug (advice arity mismatch) breaks flycheck
(setq straight-fix-flycheck nil)


(defvar bootstrap-version)
;; Bootstrap `straight.el'
(let ((bootstrap-file
       (expand-file-name "straight/repos/straight.el/bootstrap.el" user-emacs-directory))
      (bootstrap-version 5))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/raxod502/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  ;; catch emacs updates that have native compiled leftovers
  (unless (catch 'emacs-version-changed
            (load bootstrap-file nil 'nomessage))
    (when (boundp 'comp-eln-load-path)
      ;; remove leftovers, with confirmation just to be safe
      (when (yes-or-no-p (format "Delete '%s'?" (car comp-eln-load-path)))
        (delete-directory (expand-file-name (car comp-eln-load-path)) t))
      ;; and try again
      (load bootstrap-file nil 'nomessage))))


;; use-package is built into Emacs 29+; straight hooks into it below.


;; Configure use-package to use straight.el by default
(use-package straight
  :custom (straight-use-package-by-default t))


(use-package emacs
  :custom
  (completion-cycle-threshold 3)
  (tab-always-indent 'complete)
  (read-process-output-max (* 1024 1024))
  (use-package-compute-statistics t) ;; Abserve use-package-statistic
  (recentf-max-saved-items 100)
  (backup-directory-alist '(("." . "~/.emacs.d/backup"))) ;; Move emacs backup
  (backup-by-copying t)    ; Don't delink hardlinks
  (version-control t)      ; Use version numbers on backups
  (delete-old-versions t)  ; Automatically delete excess backups
  (kept-new-versions 20)   ; how much of the newest versions to keep
  (kept-old-versions 5)    ; and how much of the old
)


;; Profile emacs startup
(add-hook 'emacs-startup-hook
          (lambda ()
            (message "*** Emacs loaded in %s with %d garbage collections."
                     (format "%.2f seconds"
                             (float-time
                              (time-subtract after-init-time before-init-time)))
                     gcs-done)))


(use-package delight)


;; Improve GC
(use-package gcmh
  :demand
  :delight
  :init (gcmh-mode))


(use-package superword
  :straight nil
  :delight superword-mode
  :init (global-superword-mode))


(use-package autorevert
  :delight auto-revert-mode
  :config (global-auto-revert-mode))


(use-package bind-key)


(use-package keyfreq
  :init
  (setq keyfreq-excluded-commands
        '(self-insert-command
          abort-recursive-edit
          forward-char
          backward-char
          previous-line
          next-line
          vertico-next
          vertico-previous
          execute-extended-command
          newline
          save-buffer
          lsp-ui-doc--handle-mouse-movement
          magit-next-line
          yank))
  :config
  (keyfreq-mode)
  (keyfreq-autosave-mode))


;; Built-in linear undo/redo (C-/ undo, C-? undo-redo) + vundo for the
;; visual undo tree; replaces undo-tree.
(use-package vundo
  :bind ("C-x u" . vundo)
  :config (setq vundo-glyph-alist vundo-unicode-symbols))


(use-package windmove
  :bind (("H-w j" . windmove-down)
         ("H-w k" . windmove-up)
         ("H-w h" . windmove-left)
         ("H-w l" . windmove-right)))


(use-package windswap
  :bind (("H-w J" . windswap-down)
         ("H-w K" . windswap-up)
         ("H-w H" . windswap-left)
         ("H-w L" . windswap-right)))


(use-package window
  :straight nil
  :bind (("S-C-<left>" . shrink-window-horizontally)
         ("S-C-<right>" . enlarge-window-horizontally)
         ("S-C-<down>" . shrink-window)
         ("S-C-<up>" . enlarge-window)))


(use-package key-binding
  :straight nil
  :bind (("C-+" . text-scale-increase)
         ("C--" . text-scale-decrease)
         ("C-z" . undo)
         ("C-S-z" . undo-redo)))


(use-package avy
  :bind (("C-'" . avy-goto-char-timer)
         ("M-g f" . avy-goto-line)       ; C-c l is the LSP prefix
         ("C-c i c" . avy-copy-line)))


(use-package goto-last-change
  :bind (("C-;" . goto-last-change)))


(use-package highlight-symbol
  :bind (("<f3>" . highlight-symbol-next)
         ("<C-f3>" . highlight-symbol-at-point)
         ("<S-f3>" . highlight-symbol-prev)))


;; dumb-jump works as an xref backend: xref asks LSP first and falls back to
;; dumb-jump (rg) where no server is running.
(use-package dumb-jump
  :bind (("C-." . xref-find-definitions)
         ("C-," . xref-go-back))
  :custom
  (dumb-jump-force-searcher 'rg)
  :init (add-hook 'xref-backend-functions #'dumb-jump-xref-activate 90))


(use-package copy-word
  :straight nil
  :init
  (defun get-point (symbol &optional arg)
    "get the point"
    (funcall symbol arg)
    (point))

  (defun copy-thing (begin-of-thing end-of-thing &optional arg)
    "Copy thing between beg & end into kill ring."
    (save-excursion
      (let ((beg (get-point begin-of-thing 0))
            (end (get-point end-of-thing arg)))
        (copy-region-as-kill beg end))))

  (defun copy-word (&optional arg)
    "Copy words at point into kill-ring"
    (interactive "P")
    (copy-thing 'backward-word 'forward-word arg)
  )
  :bind ("C-s-c" . copy-word))


(use-package delete-line
  :straight nil
  :init
  (defun delete-line-no-kill ()
    (interactive)
    (delete-region
     (point)
     (save-excursion (move-end-of-line 1) (point)))
    (delete-char 1))
  :bind ("C-s-k" . delete-line-no-kill))


;; Move line or region
(use-package drag-stuff
  :init (drag-stuff-global-mode)
  :config (drag-stuff-define-keys))


(use-package image
  :straight nil
  :custom
  (image-use-external-converter t))


;; Reopen files at the last position (minibuffer history: savehist,
;; in 20_project.el).  Replaces the old `session' package.
(use-package saveplace
  :straight nil
  :init (save-place-mode 1))


(defun load-directory (dir)
  "Load .el files from DIR, skipping lock (.#foo.el) and hidden files."
  (dolist (f (directory-files dir t "\\`[^.#].*\\.el\\'"))
    (load-file f)))


;; Load all ".el" files under MYEMACS_DIR/config directory.
(setq custom-config-file (concat custom-emacs-directory "config"))
(load-directory custom-config-file)


;;; init.el ends here
