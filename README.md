# .emacs.d
My emacs config

## Setting up

## Clone repo in home directory

```bash
cd ~
git clone --recursive https://github.com/aiguofer/.emacs.d.git
```

### For MacOS
```bash
brew reinstall emacs-plus@31 --with-modern-icon --with-compress-install --with-xwidgets --skip-cask-deps
```

## Python dependencies

### Python env: Install pyenv to manage python environments

```bash
curl -L https://raw.githubusercontent.com/yyuu/pyenv-installer/master/bin/pyenv-installer | bash
```

### Install python dependencies for `lsp`.

### Pyenv init step

```bash
pyenv install 3.11
pyenv global 3.11
pyenv virtualenv 3.11 myproject
pyenv local myproject
```

### Pipx base tools

```bash
pipx ensurepath

pipx install black
pipx install ipython
pipx runpip ipython install diskcache
pipx inject --include-apps ipython sshtunnel
pipx install yapf
pipx install docformatter
pipx install pyment
pipx install proselint
pipx install 'python-lsp-server[all]'
pipx install pyright
pipx install ruff
pipx install ruff-lsp

# Mypy
pip install mypy
pipx install django-stubs[compatible-mypy]
pipx inject mypy types-certifi types-python-dateutil types-python-slugify types-pytz types-redis types-requests types-setuptools types-simplejson types-six django-types djangorestframework-types
pipx inject pyright types-certifi types-python-dateutil types-python-slugify types-pytz types-redis types-requests types-setuptools types-simplejson types-six django-types djangorestframework-types
pipx inject ruff types-certifi types-python-dateutil types-python-slugify types-pytz types-redis types-requests types-setuptools types-simplejson types-six django-types djangorestframework-types
```

## GO dependencies

### Install GO dependencies for `lsp`.

```bash
go install golang.org/x/tools/gopls@latest
go install github.com/fatih/gomodifytags@latest
brew install delve
brew install golangci-lint
```

## JavaScript

### Install JS dependencies for `lsp`.

```bash
npm i -g javascript-typescript-langserver
npm i -g typescript-language-server
npm i -g typescript
```

### Javascript dependencies

```bash
npm install -g tide prettier js-beautify vmd eslint eslint-plugin-angular
```

Install `ag`, see https://github.com/ggreer/the_silver_searcher#installing

Install `telega`
sudo rm -rf build ; mkdir build ; cd build ; cmake .. ; cmake --build . ; sudo make install
