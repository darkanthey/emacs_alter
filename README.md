# emacs_alter

Emacs config for macOS (Apple Silicon): vertico/consult, lsp-mode
(ty + ruff for Python, gopls for Go), magit, Claude Code.

The config lives in `~/.config/emacs_alter`, while state (straight packages,
eln-cache, history) lives in `~/.emacs.d`.

Below is the full from-scratch setup, in order. Steps 1–4 are required,
the rest are as needed.

---

## 1. Emacs and build tools

```bash
xcode-select --install          # C compiler: needed for tree-sitter and vterm

brew tap d12frosted/emacs-plus
brew install emacs-plus@32 --with-xwidgets
```

## 2. Hook up the config

```bash
git clone https://github.com/darkanthey/emacs_alter.git ~/.config/emacs_alter
mkdir -p ~/.emacs.d

cat > ~/.emacs.d/early-init.el <<'EOF'
;;; early-init.el --- load early config from ~/.config/emacs_alter  -*- lexical-binding: t; -*-
(load (expand-file-name "~/.config/emacs_alter/early-init.el") nil t)
EOF

cat > ~/.emacs.d/init.el <<'EOF'
;;; init.el --- load config from ~/.config/emacs_alter  -*- lexical-binding: t; -*-
(load (expand-file-name "~/.config/emacs_alter/init.el") nil t)
EOF
```

Optionally set your email for Emacs via the `EMAIL` environment variable
(used for `user-mail-address`).

## 3. Homebrew packages

```bash
brew install ripgrep fd the_silver_searcher   # search: C-c r, C-c f, C-c a, dumb-jump
brew install cmake libvterm                   # building the vterm module (step 5)
brew install node                             # JS/TS/CSS servers and prettier
brew install rust                             # building emacs-lsp-booster (step 6)
brew install imagemagick                      # viewing images in Emacs
brew install hashicorp/tap/terraform          # terraform-mode (no longer in homebrew-core)
brew install go golangci-lint                 # Go (see step 9)
```

Fonts (the main one is Hack Nerd Font; the rest are only needed for `C-c w`):

```bash
brew install --cask font-hack-nerd-font
brew install --cask font-fantasque-sans-mono-nerd-font font-go-mono-nerd-font \
  font-inconsolata-lgc-nerd-font font-iosevka-nerd-font font-monofur-nerd-font \
  font-monoid-nerd-font font-mononoki-nerd-font
```

## 4. First launch

Just start Emacs. straight.el downloads and builds all packages by itself
(a few minutes), then native compilation runs in the background
(`*Async-native-compile-log*`). Emacs may be sluggish for the first few
minutes — that's normal.

---

## 5. vterm (needed for `C-x z` and Claude Code)

vterm has a native C module that has to be built once (and again after
updating the vterm package):

```bash
cd ~/.emacs.d/straight/repos/emacs-libvterm
rm -rf build && mkdir build && cd build
cmake -DUSE_SYSTEM_LIBVTERM=yes .. && make
```

This produces `vterm-module.so`; the config (`00_shell.el`) links it into
the package automatically. If Emacs is already running:
`M-x straight-rebuild-package RET vterm`.

## 6. Faster LSP: emacs-lsp-booster

```bash
cargo install --locked --root ~/.local emacs-lsp-booster   # → ~/.local/bin
brew uninstall rust                                        # can be removed afterwards
```

lsp-mode must be built in plist mode (`LSP_USE_PLISTS=true` is set in
`early-init.el`). On a fresh install this happens automatically. **If
lsp-mode was previously built without plists, or after updating lsp-mode**,
rebuild it (with Emacs closed):

```bash
B=~/.emacs.d/straight/build
for p in lsp-mode lsp-ui consult-lsp dap-mode lsp-treemacs lsp-docker; do rm -f $B/$p/*.elc; done
rm -f ~/.emacs.d/eln-cache/*/{lsp-,dap-,consult-lsp}*.eln
/Applications/Emacs.app/Contents/MacOS/Emacs --batch \
  -l ~/.emacs.d/early-init.el -l ~/.emacs.d/init.el --eval \
  '(dolist (p (list "lsp-mode" "lsp-ui" "consult-lsp" "dap-mode" "lsp-treemacs" "lsp-docker"))
     (byte-recompile-directory (expand-file-name p "~/.emacs.d/straight/build/") 0 t))'
```

To check: in a Python buffer run `M-x lsp-describe-session` — the server
command should include `emacs-lsp-booster`.

## 7. Tree-sitter grammars

Installed automatically: the first time you open a file (Python, Go, JS, …)
treesit-auto asks whether to download the grammar — answer `y` (it is
compiled with `cc` and placed in `~/.emacs.d/tree-sitter`).

---

## 8. Python (uv only)

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh     # uv → ~/.local/bin
uv tool install ty                                  # LSP: types
uv tool install ruff                                # LSP: linter + formatter
uv tool install docformatter                        # py-docformatter
uv tool install pyment                              # py-pyment (docstrings)
uv tool install proselint                           # prose linting (md/org)
```

Emacs picks up each project's `.venv` automatically (`my/uv-activate-venv`).
For the REPL, debugger and tests, add dev dependencies to the project — in
a Python buffer press `C-c u t` (= `uv add --dev ipython debugpy pytest`).

`C-c u …` keys: `s` sync, `a` add, `d` remove, `r` run the file,
`p` pick a Python version (`uv python pin`).

## 9. Go

```bash
brew install go golangci-lint
go install golang.org/x/tools/gopls@latest
go install github.com/fatih/gomodifytags@latest     # go-tag: C-c i i / C-c i r
```

The directory where `go install` puts binaries (`go env GOBIN`, here
`~/.local/share/go/bin`) is added to Emacs's PATH in `config/00_shell.el`;
if yours differs, adjust it there.

## 10. JS / TS / CSS

```bash
npm i -g typescript typescript-language-server     # LSP for JS/TS
npm i -g vscode-langservers-extracted              # LSP for CSS
npm i -g prettier                                  # format on save (apheleia)
```

---

## 11. Claude

**Claude Code** (`C-c c c` — start, `C-c c m` — menu):

```bash
curl -fsSL https://claude.ai/install.sh | bash     # → ~/.local/bin/claude
claude                                             # log in once
```

**gptel** (chat with Claude over the API, `M-x gptel`) — needs an API key
from console.anthropic.com, as a line in `~/.authinfo`:

```
machine api.anthropic.com login apikey password <key>
```

## 12. Telegram (telega, `C-c m`) — optional

Requires TDLib ≥ 1.8.66; the stable Homebrew version is older, so build
from source (~30 minutes):

```bash
brew install gperf openssl
git clone https://github.com/tdlib/td.git ~/src/td && cd ~/src/td
mkdir build && cd build
cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$HOME/.local/tdlib \
  -DOPENSSL_ROOT_DIR=$(brew --prefix openssl) ..
cmake --build . -j 8 && cmake --install .
```

Installs into `~/.local/tdlib` without sudo; this path is set in
`telega-server-libs-prefix` (`config/60_chat.el`).

Then run `M-x telega` in Emacs — it will offer to build `telega-server`.

## 13. git mergetool via ediff

```bash
git config --global merge.tool ediff
git config --global mergetool.ediff.cmd \
  '~/.config/emacs_alter/ediff.sh "$LOCAL" "$REMOTE" "$BASE" "$MERGED"'
git config --global mergetool.ediff.trustExitCode true
```

`ediff.sh` launches a separate lightweight Emacs with `merge_init.el`.
