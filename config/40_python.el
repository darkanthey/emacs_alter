;;; .emacs --- My emacs python config -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


(use-package buftra
  :straight (:host github :repo "darkanthey/buftra.el")
  :defer
  :after python)


(use-package python
  :defer
  :delight (python-mode "Ƿ") (python-ts-mode "Ƿ")
  :config
  ;; uv: activate the project's .venv buffer-locally, so the Python shell,
  ;; dap, pytest and the LSP servers (ty, ruff) all see the right interpreter.
  ;; Runs with depth -50 so it happens before `lsp' starts on python-base-mode-hook.
  (defun my/uv-project-root ()
    "Return the nearest directory with a uv project (.venv or pyproject.toml)."
    (or (locate-dominating-file default-directory ".venv")
        (locate-dominating-file default-directory "pyproject.toml")))

  (defun my/uv-activate-venv ()
    "Use the uv-managed .venv of the current project in this buffer."
    (when-let* ((root (locate-dominating-file default-directory ".venv"))
                (venv (expand-file-name ".venv" root))
                (bin (expand-file-name "bin" venv))
                ((file-directory-p bin)))
      (setq-local python-shell-virtualenv-root venv)
      (setq-local exec-path (cons bin exec-path))
      ;; REPL: the venv's ipython (see `my/uv-add-dev-tools'), else its python.
      (setq-local python-shell-interpreter
                  (if (file-executable-p (expand-file-name "ipython" bin))
                      (expand-file-name "ipython" bin)
                    (expand-file-name "python" bin)))
      (setq-local process-environment
                  (append (list (concat "VIRTUAL_ENV=" venv)
                                (concat "PATH=" bin path-separator (getenv "PATH")))
                          process-environment))))
  (add-hook 'python-base-mode-hook #'my/uv-activate-venv -50)

  (defun my/uv--run (args)
    "Run `uv ARGS' from the project root in a compilation buffer."
    (let ((default-directory (or (my/uv-project-root) default-directory))
          ;; POSIX shell: the login shell (nushell) has no `&&'.
          (shell-file-name "/bin/sh")
          (shell-command-switch "-c"))
      (compile (concat "uv " args))))

  (defun my/uv-sync ()
    "Run `uv sync' in the project root."
    (interactive)
    (my/uv--run "sync"))

  (defun my/uv-add (packages &optional dev)
    "Run `uv add PACKAGES'; with prefix arg DEV, add to the dev group."
    (interactive (list (read-string "uv add: ") current-prefix-arg))
    (my/uv--run (concat "add " (when dev "--dev ") packages)))

  (defun my/uv-remove (packages)
    "Run `uv remove PACKAGES'."
    (interactive (list (read-string "uv remove: ")))
    (my/uv--run (concat "remove " packages)))

  (defun my/uv-run-file ()
    "Run the current file with `uv run'."
    (interactive)
    (my/uv--run (concat "run " (shell-quote-argument (buffer-file-name)))))

  (defun my/uv-python-pin (version)
    "Pick the project's Python VERSION with uv (replaces pyenv).
Writes .python-version via `uv python pin', then `uv sync' recreates .venv
with that interpreter (uv downloads it if needed).  Any version uv knows is
accepted, e.g. 3.13 or pypy@3.10; installed ones are offered first."
    (interactive
     (list (completing-read
            "Python version: "
            (delete-dups
             (mapcar (lambda (line)
                       (when (string-match "^[a-z]+-\\([0-9]+\\.[0-9]+\\)" line)
                         (match-string 1 line)))
                     (process-lines "uv" "python" "list" "--only-installed")))
            nil nil)))
    (my/uv--run (format "python pin %s && uv sync"
                        (shell-quote-argument version)))
    (message "After uv sync finishes: M-x lsp-workspace-restart, reopen buffers"))

  (defun my/uv-add-dev-tools ()
    "Add ipython (REPL), debugpy (dap) and pytest as dev dependencies."
    (interactive)
    (my/uv--run "add --dev ipython debugpy pytest"))

  (define-key python-base-mode-map (kbd "C-c u s") #'my/uv-sync)
  (define-key python-base-mode-map (kbd "C-c u t") #'my/uv-add-dev-tools)
  (define-key python-base-mode-map (kbd "C-c u p") #'my/uv-python-pin)
  (define-key python-base-mode-map (kbd "C-c u a") #'my/uv-add)
  (define-key python-base-mode-map (kbd "C-c u d") #'my/uv-remove)
  (define-key python-base-mode-map (kbd "C-c u r") #'my/uv-run-file)

  ;; ty (astral-sh/ty) type checker / language server.
  ;; The client ships inside lsp-mode (clients/lsp-python-ty.el), which is
  ;; already installed by straight, so no separate recipe is needed.
  (use-package lsp-python-ty
    :straight nil
    :after lsp-mode
    :custom
    (lsp-python-ty-clients-server-command '("ty" "server"))
    :config
    ;; ty is the only Python server installed; this guard keeps it the default
    ;; even if pylsp/pyright reappear on PATH (they share ty's priority).
    (dolist (client '(pylsp pyls pyright mspyls))
      (add-to-list 'lsp-disabled-clients client)))

  (use-package lsp-ruff
    :straight nil
    :after lsp-mode
    ;; (lsp-ruff-server-command '("ruff" "server" "--preview"))
    )
;; Format on save: `my/lsp-format-on-save' in 30_base_prog.el.
)

;; Debugger: debugpy from the project's uv .venv (`C-c u t' installs it).
;; dap starts `python -m debugpy.adapter'; debugpy itself always runs the
;; program with plain python, so ipython is used for the REPL only.
(use-package dap-python
  :straight nil                         ; part of dap-mode
  :after (dap-mode python)
  :demand t
  :custom
  (dap-python-executable "python")
  (dap-python-debugger 'debugpy)
  :config
  ;; No pyenv: resolve python via the buffer-local exec-path set by
  ;; `my/uv-activate-venv', i.e. .venv/bin/python.
  (defun dap-python--pyenv-executable-find (command)
    (executable-find command)))


(use-package python-pytest
  :custom (python-pytest-executable "uv run pytest")
  :bind
  (:map python-base-mode-map
    ("C-c b n" . python-pytest-run-def-or-class-at-point)
    ("C-c b f" . python-pytest-file)
    ("C-c b r" . python-pytest-repeat)
    )
)


(use-package py-pyment
  :straight (:host github :repo "darkanthey/py-cmd-buffer.el")
  :defer
  :custom (py-pyment-options '("--output=google")))


(use-package py-docformatter
  :straight (:host github :repo "darkanthey/py-cmd-buffer.el")
  :delight
  :defer
  ;;:hook (python-base-mode . py-docformatter-enable-on-save))
  :custom (py-docformatter-options '("--wrap-summaries=88" "--wrap-descriptions=88" "--pre-summary-newline")))


(use-package python-docstring
  :delight
  :defer
  :hook (python-base-mode . python-docstring-mode))


;;; 40_python.el ends here
