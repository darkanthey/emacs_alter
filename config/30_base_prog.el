;;; .emacs --- My emacs prog-mode config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


(setq-default tab-width 4
              go-ts-mode-indent-offset 4
              js-indent-level 2
              css-indent-offset 2
              sh-basic-offset 2
              indent-tabs-mode nil)


(use-package whitespace
  :straight nil
  :delight
  :custom
  (whitespace-style '(face trailing spaces indentation))
  (backward-delete-char-untabify-method 'hungry)
  :hook ((prog-mode . whitespace-mode)
         (text-mode . whitespace-mode)))


;; AI chat (Claude).  API key lives in auth-source, never here:
;;   ~/.authinfo(.gpg): machine api.anthropic.com login apikey password <key>
(use-package gptel
  :custom
  ;; Current Claude models reject `temperature'; don't send it.
  (gptel-temperature nil)
  :config
  (setq gptel-model 'claude-opus-5-5
        gptel-backend (gptel-make-anthropic "Claude"
                        :stream t
                        :key #'gptel-api-key-from-auth-source
                        :models '(claude-opus-5-5
                                  claude-sonnet-5-5
                                  claude-haiku-5-5))))


;; Claude Code (CLI) inside Emacs, in a vterm buffer.
;; C-c c c start/switch, C-c c s send region/command, C-c c t toggle window,
;; C-c c m menu with everything else.
(use-package claude-code
  :straight (:host github :repo "stevemolitor/claude-code.el"
             :branch "main" :files ("*.el" (:exclude "images/*")))
  :bind-keymap ("C-c c" . claude-code-command-map)
  :custom (claude-code-terminal-backend 'vterm)
  :config (claude-code-mode))


(use-package hideshow
  :hook (prog-mode . hs-minor-mode))


(use-package eldoc
  :straight nil
  :delight)


(use-package simple
  :straight nil
  :delight visual-line-mode
  :init (global-visual-line-mode))


;; LSP base
(use-package lsp-mode
  :init (setq lsp-keymap-prefix "C-c l")
  ;; Not global C-c C-c / C-c C-l: major modes own those (python-shell-send-*).
  ;; Code actions: C-c . (also C-c l a a).  Start manually: M-x lsp.
  :bind (:map lsp-mode-map
              ("C-c ." . lsp-execute-code-action))
  :delight (lsp-mode " 𝝌")
  :custom
  (lsp-log-io nil)
  (lsp-enable-folding nil)
  (lsp-restart 'auto-restart)
  (lsp-enable-file-watchers nil)
  :hook ((python-base-mode . lsp)
         (go-ts-mode . lsp)
         (rust-ts-mode . lsp)
         ;; *-base-mode: parents of both classic and tree-sitter modes
         ;; (treesit-auto opens js-ts-mode, typescript-ts-mode, css-ts-mode).
         (js-base-mode . lsp)
         (typescript-ts-base-mode . lsp)
         (css-base-mode . lsp)
         (lsp-mode . lsp-enable-which-key-integration)
         (lsp-mode . lsp-diagnostics-modeline-mode)
         (lsp-managed-mode . my/lsp-format-on-save))
  :config
  ;; Python (ruff) and Go (gopls): format + organize imports on save;
  ;; Rust (rust-analyzer -> rustfmt): format only.  Only while a server
  ;; manages the buffer, so saving never fails without one.
  (defun my/lsp-format-on-save ()
    (when (derived-mode-p 'python-base-mode 'go-ts-mode 'rust-ts-mode)
      (if lsp-managed-mode
          (progn (add-hook 'before-save-hook #'lsp-format-buffer t t)
                 (unless (derived-mode-p 'rust-ts-mode)
                   (add-hook 'before-save-hook #'lsp-organize-imports t t)))
        (remove-hook 'before-save-hook #'lsp-format-buffer t)
        (remove-hook 'before-save-hook #'lsp-organize-imports t)))))


;; emacs-lsp-booster (github.com/blahgeek/emacs-lsp-booster): a proxy that
;; turns server JSON into Elisp bytecode, which Emacs reads much faster.
;; Only kicks in when the binary is on PATH and lsp-mode was built with
;; plists (LSP_USE_PLISTS in early-init.el).  After changing either, rebuild:
;;   M-: (dolist (p '("lsp-mode" "lsp-ui" "consult-lsp" "dap-mode"
;;                    "lsp-treemacs" "lsp-docker")) (straight-rebuild-package p))
;; and delete ~/.emacs.d/eln-cache/*/lsp-*.eln, dap-*.eln, consult-lsp-*.eln.
(with-eval-after-load 'lsp-mode
  (defun my/lsp-booster--json-parse (old-fn &rest args)
    "Read bytecode from emacs-lsp-booster, else parse JSON."
    (or (when (eq (following-char) ?#)
          (let ((bytecode (read (current-buffer))))
            (when (byte-code-function-p bytecode)
              (funcall bytecode))))
        (apply old-fn args)))
  (advice-add 'json-parse-buffer :around #'my/lsp-booster--json-parse)

  (defun my/lsp-booster--command (old-fn cmd &optional test?)
    "Run the LSP server CMD through emacs-lsp-booster when possible."
    (let ((result (funcall old-fn cmd test?)))
      (if (and (not test?)
               (not (file-remote-p default-directory))
               lsp-use-plists
               (executable-find "emacs-lsp-booster"))
          (progn
            (when-let* ((full (executable-find (car result))))
              (setcar result full))
            (cons "emacs-lsp-booster" result))
        result)))
  (advice-add 'lsp-resolve-final-command :around #'my/lsp-booster--command))


(use-package lsp-ui
  :after lsp-mode
  :commands lsp-ui-mode
  :hook (lsp-mode . lsp-ui-mode)
  ;; Only in LSP buffers.  C-c I stays consult-imenu everywhere.
  :bind (:map lsp-mode-map
              ("C-c d" . lsp-ui-doc-show)
              :map lsp-command-map
              ("i" . lsp-ui-imenu))             ; C-c l i
  :custom
  (lsp-ui-doc-position 'bottom)
  (lsp-ui-doc-enable t)
  (lsp-ui-peek-enable t)
  (lsp-ui-sideline-enable t)
  (lsp-ui-imenu-enable t)
  :config
  ;; Emacs 31+: `display-buffer-in-child-frame' reuses any child frame
  ;; whose `share-child-frame' matches (nil = nil), so lsp-ui-doc hijacked
  ;; vertico-posframe's frame and M-x showed docs instead of commands.
  ;; A unique value makes lsp-ui-doc keep its own child frame.
  (add-to-list 'lsp-ui-doc-frame-parameters '(share-child-frame . lsp-ui-doc)))


;; optionally if you want to use debugger
(use-package dap-mode
  :after lsp-mode
  :commands dap-debug
  :bind (("C-c C-m" . dap-debug)
         :map dap-mode-map
         ("C-s-j" . dap-next)            ; C-s-k stays delete-line-no-kill
         ("C-s-m" . dap-step-in)
         ("C-s-n" . dap-step-out))
  :custom
  (dap-auto-configure-features '(sessions locals controls tooltip))
  (dap-ui-mode t)
  (dap-tooltip-mode t)
  (dap-ui-controls-mode t))


;; Emacs Lisp package linter
(use-package package-lint
  :defer)


(use-package flycheck
  :demand
  :delight (flycheck-mode " ∱")
  ;; Next / previous error; the message is shown by lsp-ui-sideline and in
  ;; the echo area (replaces flycheck-tip).
  :bind (("s-k" . flycheck-next-error)
         ("s-j" . flycheck-previous-error))
  :config
    (global-flycheck-mode)
    (add-to-list 'flycheck-checkers 'proselint)
    (setq-default flycheck-highlighting-mode 'lines)
    ;; Define fringe indicator / warning levels
    (define-fringe-bitmap 'flycheck-fringe-bitmap-ball
      (vector #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00011100
              #b00111110
              #b00111110
              #b00111110
              #b00011100
              #b00000000
              #b00000000
              #b00000000
              #b00000000
              #b00000000))
    (flycheck-define-error-level 'error
      :severity 2
      :overlay-category 'flycheck-error-overlay
      :fringe-bitmap 'flycheck-fringe-bitmap-ball
      :fringe-face 'flycheck-fringe-error)
    (flycheck-define-error-level 'warning
      :severity 1
      :overlay-category 'flycheck-warning-overlay
      :fringe-bitmap 'flycheck-fringe-bitmap-ball
      :fringe-face 'flycheck-fringe-warning)
    (flycheck-define-error-level 'info
      :severity 0
      :overlay-category 'flycheck-info-overlay
      :fringe-bitmap 'flycheck-fringe-bitmap-ball
      :fringe-face 'flycheck-fringe-info))


(flycheck-define-checker proselint
  "A linter for prose."
  :command ("proselint" source-inplace)
  :error-patterns
  ((warning line-start (file-name) ":" line ":" column ": "
            (id (one-or-more (not (any " "))))
            (message (one-or-more not-newline)
                     (zero-or-more "\n" (any " ") (one-or-more not-newline)))
            line-end))
  :modes (text-mode markdown-mode gfm-mode org-mode))


(use-package flycheck-color-mode-line
  :after flycheck
  :hook (flycheck-mode . flycheck-color-mode-line-mode))


(use-package yasnippet
  :defer 2
  :delight (yas-minor-mode " 𝛄")
  :bind (:map yas-minor-mode-map
              ("TAB" . nil)
              ([tab] . nil))
  :config (yas-global-mode 1))


(use-package yasnippet-snippets
  :defer
  :after yasnippet)


(use-package consult-yasnippet
  :bind ("C-c y" . consult-yasnippet))


;;; 30_base_prog.el ends here
