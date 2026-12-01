# emacs_alter

Emacs config for macOS (Apple Silicon) and Linux: vertico/consult, lsp-mode
(ty + ruff for Python, gopls for Go, rust-analyzer for Rust), magit, Claude Code.

The config lives in `~/.config/emacs_alter`, while state (straight packages,
eln-cache, history) lives in `~/.emacs.d`.

Below is the full from-scratch setup, in order. Steps 1–4 are required,
the rest are as needed. Steps 1 and 3 have separate macOS and Linux
instructions; everything after that is the same on both, except where a
step says otherwise. Linux specifics are collected in
[Linux notes](#linux-notes).

---

## 1. Emacs and build tools

You need a recent Emacs (30 or newer) built with native compilation and
tree-sitter, plus a C compiler (for tree-sitter grammars and vterm).

**macOS:**

```bash
xcode-select --install          # C compiler: needed for tree-sitter and vterm

brew tap d12frosted/emacs-plus
brew install emacs-plus@32 --with-xwidgets
```

**Linux (Ubuntu):**

```bash
sudo apt install build-essential git curl
sudo snap install emacs --classic     # apt's Emacs is often too old (< 30)
```

Check with `emacs --version` (should be 30+). The snap is built with
native compilation and tree-sitter; alternatively build Emacs from source
with `--with-native-compilation --with-tree-sitter`.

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

## 3. System packages

**macOS (Homebrew):**

```bash
brew install ripgrep fd the_silver_searcher   # search: C-c r, C-c f, C-c a, dumb-jump
brew install cmake libvterm                   # building the vterm module (step 5)
brew install node                             # JS/TS/CSS servers and prettier
brew install rust                             # emacs-lsp-booster (step 6), Rust (step 10)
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

**Linux (Ubuntu):**

```bash
sudo apt install ripgrep fd-find silversearcher-ag   # search
sudo apt install cmake libtool-bin libvterm-dev      # vterm module (step 5)
sudo apt install nodejs npm                          # JS/TS/CSS servers and prettier
sudo apt install imagemagick libnotify-bin           # images; desktop notifications
curl https://sh.rustup.rs -sSf | sh                  # emacs-lsp-booster (step 6), Rust (step 10)
mkdir -p ~/.local/bin && ln -s "$(command -v fdfind)" ~/.local/bin/fd   # Ubuntu names it fdfind
```

Go and terraform on Ubuntu: install Go from
[go.dev/dl](https://go.dev/dl/) (apt's version is usually old; see step 9),
terraform from
[HashiCorp's repo](https://developer.hashicorp.com/terraform/install).

Fonts on Ubuntu: download the Nerd Fonts you want from
[nerdfonts.com](https://www.nerdfonts.com/font-downloads) (at least
**Hack**), unpack them into `~/.local/share/fonts`, then run `fc-cache -f`.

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
```

lsp-mode must be built in plist mode (`LSP_USE_PLISTS=true` is set in
`early-init.el`). On a fresh install this happens automatically. **If
lsp-mode was previously built without plists, or after updating lsp-mode**,
rebuild it (with Emacs closed):

```bash
B=~/.emacs.d/straight/build
for p in lsp-mode lsp-ui consult-lsp dap-mode lsp-treemacs lsp-docker; do rm -f $B/$p/*.elc; done
rm -f ~/.emacs.d/eln-cache/*/{lsp-,dap-,consult-lsp}*.eln
emacs --batch \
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
brew install go golangci-lint                       # Ubuntu: Go from go.dev/dl, golangci-lint via its install script
go install golang.org/x/tools/gopls@latest
go install github.com/fatih/gomodifytags@latest     # go-tag: C-c i i / C-c i r
```

The directory where `go install` puts binaries (`go env GOBIN`, here
`~/.local/share/go/bin`) is added to Emacs's PATH in `config/00_shell.el`;
if yours differs, adjust it there.

## 10. Rust

Uses the built-in `rust-ts-mode`, rust-analyzer via lsp-mode (with clippy
diagnostics and rustfmt on save) and [cargo.el](https://github.com/kwrooijen/cargo.el)
for cargo commands.

**macOS** (`rust` from step 3 already includes cargo, rustfmt and clippy):

```bash
brew install rust-analyzer
```

**Linux (Ubuntu)** (rustup from step 3; installs into `~/.cargo/bin`,
which the config adds to Emacs's PATH):

```bash
rustup component add rust-analyzer rust-src rustfmt clippy
```

The Rust tree-sitter grammar is offered on the first `.rs` file (step 7).

Keys in Rust buffers: `C-c b n` test at point, `C-c b f` tests in file,
`C-c b r` cargo run, `C-c i a` / `C-c i e` start/end of function; all
cargo commands live under `C-c C-c` (`C-c C-c C-b` build, `C-c C-c C-t`
test, `C-c C-c C-k` check, `C-c C-c C-a` add, …). LSP is under `C-c l`
as in other languages.

## 11. JS / TS / CSS

```bash
npm i -g typescript typescript-language-server     # LSP for JS/TS
npm i -g vscode-langservers-extracted              # LSP for CSS
npm i -g prettier                                  # format on save (apheleia)
```

---

## 12. Claude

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

## 13. Telegram (telega, `C-c m`) — optional

Requires TDLib ≥ 1.8.66; the stable Homebrew version is older.

```bash
brew install gperf openssl
git clone https://github.com/tdlib/td.git ~/Code/libs/td && cd ~/Code/libs/td
mkdir build && cd build
cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$HOME/.local/tdlib \
  -DOPENSSL_ROOT_DIR=$(brew --prefix openssl) ..
cmake --build . -j 8 && cmake --install .
```

Installs into `~/.local/tdlib` without sudo; this path is set in
`telega-server-libs-prefix` (`config/60_chat.el`).

Then run `M-x telega` in Emacs — it will offer to build `telega-server`.

## 14. git mergetool via ediff

```bash
git config --global merge.tool ediff
git config --global mergetool.ediff.cmd \
  '~/.config/emacs_alter/ediff.sh "$LOCAL" "$REMOTE" "$BASE" "$MERGED"'
git config --global mergetool.ediff.trustExitCode true
```

`ediff.sh` launches a separate lightweight Emacs with `merge_init.el`.
On macOS it uses `/Applications/Emacs.app`, on Linux `emacs` from `PATH`.

---

## Linux notes

The config itself runs unchanged on Linux (examples use Ubuntu); the
differences are:

- **PATH.** `config/00_shell.el` prepends `~/.local/bin`,
  `~/.local/share/go/bin`, `~/.cargo/bin`, `/opt/homebrew/bin` and
  `/usr/local/bin` to Emacs's PATH. Missing dirs are harmless. If your tools live elsewhere
  (e.g. `~/go/bin`, or `/usr/local/go/bin` for Go from go.dev), add them
  to that list.
- **Notifications** go through `notify-send` (package `libnotify-bin`)
  instead of macOS Notification Center.
- **Font size.** The frame font is `Hack Nerd Font 24` (in `early-init.el`,
  mode line 18 in `init.el`), tuned for a Retina display. On a
  standard-DPI screen lower it to ~12–14, or change it on the fly with
  `C-c w`.
- **Keys.** There is no Cmd key; everything uses `C-`/`M-` bindings, so
  nothing changes. GNOME may grab some `M-<key>` or `C-M-<key>` combos —
  free them in Settings → Keyboard if needed.
- **vterm** builds against the system `libvterm` (step 5 works as is).
  If the build fails, check that `libvterm-dev` is installed, or drop
  `-DUSE_SYSTEM_LIBVTERM=yes` to use the bundled copy.
- **Wayland** (Ubuntu's default session): the snap build is pgtk, so fonts
  and HiDPI scaling work natively.
- **xwidgets** (the embedded WebKit browser) is macOS-only in this setup;
  nothing in the config depends on it.
