# .emacs.d
My emacs config

## Setting up

## Clone repo in home directory

```bash
cd ~
git clone --recursive https://github.com/aiguofer/.emacs.d.git
```

## Python

### Python env: Install pyenv to manage python environments

```bash
curl -L https://raw.githubusercontent.com/yyuu/pyenv-installer/master/bin/pyenv-installer | bash
```

### Install python dependencies for `lsp`.

```bash
npm install -g pyright
```

### Python dependencies

```bash
$ python3 -m venv ~/.env
$ source ~/.env/bin/activate
(env) $ pip install pipx
(env) $ pipx install pipx
(env) $ pipx ensurepath
(env) $ deactivate

source ~/.zprofile
pipx install black
pipx install flake8
pipx install ipython
pipx inject --include-apps --include-deps ipython jupyter
pipx inject --include-apps --include-deps ipython jupyterlab
pipx inject --include-apps --include-deps ipython jupytext
pipx runpip ipython install diskcache
pipx inject --include-apps ipython sshtunnel
pipx install isort
pipx install mypy
pipx install pylint
pipx install docformatter
pipx install pyment
pipx install proselint
pipx install "python-language-server[all]"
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
