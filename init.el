;;; .emacs --- My emacs config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


(add-to-list 'default-frame-alist
             '(font . "Hack 16"))
(set-face-attribute 'mode-line nil :font "Hack 14")

;; (setq my-font-list
;;       '("Hack" "Fantasque Sans Mono" "Fira Code Light" "Go mono" "IBM 3270"
;;         "Inconsolata" "Iosevka Light" "Monofur" "Monoid" "mononoki"))

;; (defun my-set-frame-font (font-name size &optional frames)
;;   "Set font to one of the fonts from `my-font-list'
;; Argument FRAMES has the same meaning as for `set-frame-font'"
;;   (interactive
;;    (list (ivy-read "Font name: " my-font-list)
;;          (read-number "Font size: ")))
;;   (set-frame-font
;;    (format "%s:pixelsize=%d:antialias=true:autohint=true" font-name size)
;;    nil frames))

;; (global-set-key (kbd "C-c q") #'my-set-frame-font)


;; Native comp
(setq comp-speed 3)


;; Hide: Package cl is deprecated
(setq byte-compile-warnings '(cl-functions))


;; Move to top to fix package-selected-package
;; see https://github.com/jwiegley/use-package/issues/397
(setq user-init-file (or load-file-name (buffer-file-name)))
(setq custom-emacs-directory (file-name-directory user-init-file))
(setq custom-file (make-temp-file "emacs-custom"))


;; Use UTF8 everywhere, see https://thraxys.wordpress.com/2016/01/13/utf-8-in-emacs-everywhere-forever/
(setq locale-coding-system 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(set-selection-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)
(set-language-environment 'utf-8)
(prefer-coding-system 'utf-8)
(when (display-graphic-p)
   (setq x-select-request-type '(UTF8_STRING COMPOUND_TEXT TEXT STRING)))

;; Set system-type
(defvar linux-p (eq system-type 'gnu/linux) "True if using Linux, nil otherwise")
(defvar macosx-p (eq system-type 'darwin) "True if using Mac OS X, nil otherwise")
(defvar mswindows-p (eq system-type 'windows-nt) "True if using windows, nil otherwise")


;; Don't ask about killing process buffers on shutdown
;; https://emacs.stackexchange.com/questions/14509/kill-process-buffer-without-confirmation
(setq kill-buffer-query-functions (delq 'process-kill-buffer-query-function kill-buffer-query-functions))


(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(setq inhibit-startup-screen t)

(setq ring-bell-function 'ignore)

;; Allow typing y/n instead of yes/no
(defalias 'yes-or-no-p 'y-or-n-p)


;; Load elp file first
(setq load-prefer-newer t)


(add-hook 'after-save-hook 'executable-make-buffer-file-executable-if-script-p)


;; enable up/down case region key shortcuts
(put 'downcase-region 'disabled nil)
(put 'upcase-region 'disabled nil)


(setq straight-fix-flycheck t)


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


;; Install use-package
(straight-use-package 'use-package)


;; Configure use-package to use straight.el by default
(use-package straight
  :custom (straight-use-package-by-default t))


(setq read-process-output-max (* 1024 1024))


;; Abserve use-package-statistic
(setq use-package-compute-statistics t)


;; Profile emacs startup
(add-hook 'emacs-startup-hook
          (lambda ()
            (message "*** Emacs loaded in %s with %d garbage collections."
                     (format "%.2f seconds"
                             (float-time
                              (time-subtract after-init-time before-init-time)))
                     gcs-done)))


;; Move emacs backup
(setq backup-directory-alist '(("." . "~/.emacs.d/backup"))
      backup-by-copying t    ; Don't delink hardlinks
      version-control t      ; Use version numbers on backups
      delete-old-versions t  ; Automatically delete excess backups
      kept-new-versions 20   ; how much of the newest versions to keep
      kept-old-versions 5    ; and how much of the old
      )


(use-package delight)


;; Improve GC
(use-package gcmh
  :demand
  :delight
  :init (gcmh-mode))


(use-package subword
  :disabled
  :delight
  :init (global-subword-mode))


(use-package superword
  :straight nil
  :delight superword-mode
  :init (global-superword-mode))


(use-package autorevert
  :delight auto-revert-mode
  :config (global-auto-revert-mode))


(use-package avy
  :bind (("C-c i g" . avy-goto-line)
         ("C-c i c" . avy-copy-line)))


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
          helm-next-line
          helm-previous-line
          helm-M-x
          ivy-next-line
          ivy-previous-line
          counsel-M-x
          newline
          proj-open-file
          save-buffer
          lsp-ui-doc--handle-mouse-movement
          magit-next-line
          yank))
  :config
  (keyfreq-mode)
  (keyfreq-autosave-mode))


(use-package goto-last-change
  :bind (("C-;" . goto-last-change)))


(use-package ignoramus
  :init (ignoramus-setup))


(use-package windmove
  :bind (("M-j" . windmove-left)
         ("M-i" . windmove-up)
         ("M-k" . windmove-down)
         ("M-q" . windmove-right)))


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
         ("C-z" . undo)))


(use-package highlight-symbol
  :bind (("<f3>" . highlight-symbol-next)
         ("<C-f3>" . highlight-symbol-at-point)
         ("<S-f3>" . highlight-symbol-prev)))


(use-package dumb-jump
  :bind (("C-." . dumb-jump-go)
         ("C-," . dumb-jump-back)
         ("M-g q" . dumb-jump-quick-look)
         ("M-g x" . dumb-jump-go-prefer-external)
         ("M-g z" . dumb-jump-go-prefer-external-other-window))
  :config (setq dumb-jump-selector 'ivy))


;; Move line or region
(use-package drag-stuff
  :delight
  :init (drag-stuff-global-mode)
  :config (drag-stuff-define-keys))


(use-package session
  :init (session-initialize))


(defun load-directory (dir)
  (let ((load-it (lambda (f)
		   (load-file (concat (file-name-as-directory dir) f)))
		 ))
    (mapc load-it (directory-files dir nil "\\.el$"))))


;; Load all ".el" files under MYEMACS_DIR/config directory.
(setq custom-config-file (concat custom-emacs-directory "config"))
(load-directory custom-config-file)


;;; init.el ends here
