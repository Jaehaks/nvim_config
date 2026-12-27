# nvim_config

Personal Neovim config written in Lua and managed by [lazy.nvim](https://github.com/folke/lazy.nvim).

- Primary target : Windows 10 / 11
- Tested with : Neovim `v0.13.0`

## Installation for Windows

### 1. Environment variables


| Variable          | Value                                      | Purpose                                                                 |
| ----------------- | ------------------------------------------ | ----------------------------------------------------------------------- |
| `HOME`            | `%USERPROFILE%`                            | base of the paths in `core/paths.lua`                                   |
| `CC`              | `gcc`                                      | build parsers of nvim-treesitter (`main` branch)                        |
| `XDG_CONFIG_HOME` | `%USERPROFILE%\.config`                    | config (`nvim`)                                                         |
| `XDG_DATA_HOME`   | `%USERPROFILE%\.config`                    | data (`nvim-data`)                                                      |
| `XDG_STATE_HOME`  | `%USERPROFILE%\.config`                    | state (shada file)                                                      |
| `XDG_CACHE_HOME`  | `%USERPROFILE%\.config\nvim-data\cache`    | cache (luac, `sqlite3.dll` of snacks.nvim, ruff cache) for fast loading |
| `NVIM_LOG_FILE`   | `%USERPROFILE%\.config\nvim-data\nvim.log` | log file. It must be a file path after `v0.12`                          |


Add these to user environment variable `PATH`. Scoop packages are added by scoop itself.

- `%USERPROFILE%\.config\Dotfiles\clink\usercmds`
- `%USERPROFILE%\.config\installed\Git\cmd`
- `%USERPROFILE%\.config\installed\node_current` (symlink, for nvim-treesitter's main branch)
- `%USERPROFILE%\.config\installed\Python\current` (for python provider)
- `%USERPROFILE%\.config\installed\Python\current\Scripts` (for python provider)
- `%USERPROFILE%\.config\installed\MiKTeX\miktex\bin\x64` (for texflow.nvim)
- `%USERPROFILE%\.config\installed\sioyek_current` (for texflow.nvim)
- `%USERPROFILE%\.local\bin` (Claude Code)

> [!NOTE]
> `XDG_RUNTIME_DIR` doesn't need to be set. Neovim uses a temp folder for short-lived files by default.

The `bin` directory of mason is prepended to `PATH` by `core/lsp.lua`, so it doesn't need to be added.

### ConPTY for Windows Terminal

#### Background

The built-in terminal of neovim (`:terminal`) runs programs through ConPTY, the pseudo console of Windows.
By default, neovim uses the native ConPTY included in Windows. It is old, especially in Windows 10, and is updated only with the OS.
It causes these display problems when some tui apps are opened in the neovim terminal (like claudecode.nvim) :

- The prompt line is split and shown over two lines
- Some characters remain on the screen after deleting, especially for non-english word

If new `conpty.dll` is next to `nvim.exe`, neovim uses it instead of the native one in Windows.
`OpenConsole.exe` is the console host which is run by `conpty.dll`.
See [`:help terminal-conpty`](https://neovim.io/doc/user/terminal.html#terminal-conpty). Which ConPTY is loaded is written in `$NVIM_LOG_FILE`.

The advantages are :

- The latest fixes of Windows Terminal are applied to the neovim terminal without updating Windows
- Since `v1.22`, ConPTY passes the output of a program to the terminal almost as it is, instead of redrawing it from its own screen buffer.
  The screen is less likely to differ from what the program draws
- Width calculation of wide characters such as Korean is improved
- Only neovim is affected. System files are not changed

#### Installation

Copy `conpty.dll` and `OpenConsole.exe` to the `bin` folder of neovim (next to `nvim.exe`).
Do this after neovim is installed by [scoop](#2-scoop-packages).

1. Download the latest `Microsoft.Windows.Console.ConPTY.<version>.nupkg` from `Assets` of [microsoft/terminal releases](https://github.com/microsoft/terminal/releases)
2. A `.nupkg` file is a zip file. Change the extension to `.zip` and extract it
3. Close all neovim instances and copy these two files to `%USERPROFILE%\scoop\apps\neovim\current\bin` (for x64)
	- `<nupkg path>\runtimes\win-x64\native\conpty.dll`
	- `<nupkg path>\build\native\runtimes\x64\OpenConsole.exe`
4. Use windows terminal as terminal emulator for neovim

> [!CAUTION]
> Use the two files from the same package. `scoop update neovim` creates a new version folder, so copy them again after the update.

### 2. Scoop packages

```powershell
scoop bucket add extras

# used by neovim
scoop install neovim neovim-qt mingw-winlibs tree-sitter ripgrep fd curl gh gitui imagemagick deno
scoop install 7zip unzip gzip tar wget

# used outside of neovim (optional)
scoop install clink windows-terminal yazi ffmpeg jq poppler fzf zoxide bat clipboard unar
scoop install uutils-coreutils sed grep gawk eza zip scoop-search ghostscript biber lua luarocks rustup
```

#### Used by neovim

| Package                                                   | Used by                                                            |
| --------------------------------------------------------- | ------------------------------------------------------------------ |
| [neovim](https://github.com/neovim/neovim)                |                                                                    |
| [neovim-qt](https://github.com/equalsraf/neovim-qt)       | GUI (optional)                                                     |
| [mingw-winlibs](https://winlibs.com/)                     | `gcc` for nvim-treesitter                                          |
| [tree-sitter](https://tree-sitter.github.io/tree-sitter/) | nvim-treesitter `main` branch (`0.25.0` or later)                  |
| [ripgrep](https://github.com/BurntSushi/ripgrep)          | snacks.nvim, grug-far.nvim, todo-comments.nvim, md-utility.nvim    |
| [fd](https://github.com/sharkdp/fd)                       | snacks.nvim, md-utility.nvim                                       |
| [curl](https://github.com/curl/curl)                      | translate.nvim, mason.nvim                                         |
| [gh](https://cli.github.com/)                             | blink-cmp-git (run `gh auth login` once)                           |
| [gitui](https://github.com/gitui-org/gitui)               | gitui.nvim                                                         |
| [imagemagick](https://github.com/ImageMagick/ImageMagick) | image preview of md-utility.nvim (the terminal must support sixel) |
| [deno](https://github.com/denoland/deno)                  | build of peek.nvim (markdown preview)                              |
| [7zip](https://7-zip.org/)                                | package installation of mason.nvim                                 |
| [unzip](https://infozip.sourceforge.net/)                 | package installation of mason.nvim                                 |
| [gzip](https://www.gnu.org/software/gzip/)                | package installation of mason.nvim                                 |
| [tar](https://www.gnu.org/software/tar/)                  | package installation of mason.nvim                                 |
| [wget](https://www.gnu.org/software/wget/)                | package installation of mason.nvim                                 |

#### Used outside of neovim

| Package                                                   | Purpose                          |
| --------------------------------------------------------- | -------------------------------- |
| [clink](https://github.com/chrisant996/clink)             | shell (line editing for cmd)     |
| [windows-terminal](https://github.com/microsoft/terminal) | terminal                         |
| [yazi](https://github.com/sxyazi/yazi)                    | file manager. See the note below |
| [ffmpeg](https://github.com/FFmpeg/FFmpeg)                | yazi                             |
| [jq](https://github.com/jqlang/jq)                        | yazi                             |
| [poppler](https://poppler.freedesktop.org/)               | yazi                             |
| [fzf](https://github.com/junegunn/fzf)                    | yazi, clink                      |
| [zoxide](https://github.com/ajeetdsouza/zoxide)           | yazi, clink                      |
| [bat](https://github.com/sharkdp/bat)                     | yazi                             |
| [clipboard](https://github.com/Slackadays/Clipboard)      | yazi                             |
| [unar](https://theunarchiver.com/command-line)            | yazi (lsar.yazi)                 |
| [uutils-coreutils](https://github.com/uutils/coreutils)   | linux commands                   |
| [sed](https://www.gnu.org/software/sed/)                  | linux commands                   |
| [grep](https://www.gnu.org/software/grep/)                | linux commands                   |
| [gawk](https://www.gnu.org/software/gawk/)                | linux commands                   |
| [eza](https://github.com/eza-community/eza)               | linux commands                   |
| [zip](https://infozip.sourceforge.net/)                   | linux commands                   |
| [scoop-search](https://github.com/shilangyu/scoop-search) | search scoop packages            |
| [ghostscript](https://www.ghostscript.com/)               | latex tools                      |
| [biber](https://github.com/plk/biber)                     | latex tools                      |
| [lua](https://www.lua.org/)                               | language toolchains              |
| [luarocks](https://luarocks.org/)                         | language toolchains              |
| [rustup](https://github.com/rust-lang/rustup)             | language toolchains              |

> [!NOTE]
> On Windows, neovim uses `oil.nvim` as the file explorer. `yazi.nvim` is loaded only on Linux.

### 3. Manual installation

1. [Git](https://git-scm.com/download/win) : lazy.nvim, gitsigns.nvim, neogit, diffview.nvim
	- `diffopt` in `core/options.lua` expects the same settings in git
	```powershell
	git config --global diff.indentHeuristic true
	git config --global diff.algorithm histogram
	```

2. [PowerShell 7](https://github.com/PowerShell/PowerShell/releases) : mason.nvim
3. [node.js](https://nodejs.org/en/download) : mason.nvim (`npm`), nvim-treesitter
	- Use the portable version, `v23` or later
4. Python and [uv](https://github.com/astral-sh/uv) : See [Python provider](#5-python-provider)
	- `uv` installed by `pip` instead of `scoop` for general usage.
5. [MiKTeX](https://miktex.org/download) : `latexmk` and `pdflatex` for `texflow.nvim`
	- It is more convenient for installing latex packages than the `scoop` package
6. [sioyek](https://github.com/ahrm/sioyek) : default pdf viewer of texflow.nvim (forward / inverse search)
	- [SumatraPDF](https://www.sumatrapdfreader.org/free-pdf-reader) is also good choice.
7. [MATLAB](https://www.mathworks.com/products/matlab.html) : matlab-language-server, nvim-dap-matlab
	- The candidates of install path are listed in `check_matlab_dir()` of `core/paths.lua`. Add yours if it is different
9. [Claude Code](https://code.claude.com/docs) : claudecode.nvim
10. [Obsidian](https://obsidian.md/download) : personal markdown notes (optional)
	- Vault : `~/Obsidian_Nvim/Personal`, `~/Obsidian_Nvim/Project`
11. Fonts : `FiraCode Nerd Font Mono`, `나눔고딕` (`guifont` / `guifontwide`)

### 4. Mason packages

`mason.nvim` is loaded only by the `:Mason` command and nothing is installed automatically.
Run `:Mason` first, then install the packages below.

```vim
:MasonInstall lua-language-server matlab-language-server basedpyright ty ruff texlab json-lsp marksman clangd neocmakelsp
:MasonInstall stylua tex-fmt bibtex-tidy debugpy
```

* 🟩 required lsp
	- lua-language-server (lua)
	- basedpyright (python) : type check, hover
	- ty (python) : completion, definition
	- matlab-language-server (matlab)
	- texlab (tex, bib)
	- json-lsp (json)
	- marksman (markdown)
	- clangd (c, cpp)
	- neocmakelsp (cmake)

* 🟩 required linter
	- ruff (python)

* 🟩 required formatter
	- stylua (lua)
	- ruff (python)
	- tex-fmt (tex)
	- bibtex-tidy (bib)

* 🟩 required debugger
	- debugpy (python)

`pyrefly`, `harper-ls` and `makefile-lsp` are configured in `core/lsp.lua` but disabled.

### 5. Python provider

`vim.g.python3_host_prog` is set to `~/.config/.Nvim_venv/Scripts/python` by `core/paths.lua`.
It is required for the inverse search of texflow.nvim.

```powershell
# install uv into the global python
pip install uv
# create a venv only for neovim
uv venv "$HOME\.config\.Nvim_venv"
# install pynvim into the venv (activation is not needed)
uv pip install --python "$HOME\.config\.Nvim_venv\Scripts\python.exe" pynvim
```

### 6. Other providers
The perl, ruby and node.js providers are disabled in `core/options.lua`, because no plugin uses them.
To use the node.js provider, remove `vim.g.loaded_node_provider = 0` and run `npm install -g neovim`.

### 6. First start

1. Clone this repository to `%USERPROFILE%\.config\nvim`
2. Start `nvim`. lazy.nvim is cloned and the plugins are installed automatically
3. Open a file of a supported filetype. nvim-treesitter installs its parsers at that time
4. Install the mason packages
5. Run `:UpdateRemotePlugins` if `nvim-data/rplugin.vim` isn't created (texflow.nvim)
6. Check the result with `:checkhealth`

## Installation for Ubuntu 22.04

> [!WARNING]
> The commands in this section aren't tested on a real Ubuntu machine with the current config.

Many `apt` packages of Ubuntu 22.04 are too old for this config, so some tools are installed from their own release.
Executables which are installed manually are put in `~/.local/bin`. Create it and add it to `PATH` first.

```bash
mkdir -p ~/.local/bin
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc   # use ~/.bashrc for bash
source ~/.zshrc
```

### 1. Neovim

The `apt` version is too old. Use the release file.

```bash
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
ln -s /opt/nvim-linux-x86_64/bin/nvim ~/.local/bin/nvim
nvim --version   # check the version
```

### 2. Basic packages

```bash
sudo apt-get update
sudo apt-get install -y git curl wget unzip tar gzip   # mason.nvim, lazy.nvim
sudo apt-get install -y build-essential                # gcc for nvim-treesitter
sudo apt-get install -y ripgrep fd-find                # snacks.nvim, grug-far.nvim, todo-comments.nvim
sudo apt-get install -y xclip                          # system clipboard
sudo apt-get install -y python3 python3-venv python3-pip
```

1. `fd-find` : The executable name is `fdfind` in Ubuntu, but the plugins look for `fd`. Make a link

	```bash
	ln -s $(which fdfind) ~/.local/bin/fd
	```

2. `xclip` : It is set as the clipboard provider in `core/options.lua`. It also shares the clipboard with Windows in WSL
3. `python3` : `3.10` is installed by default

### 3. node.js

It is needed by mason.nvim (`npm`) and nvim-treesitter. `apt` installs `v12`, but `v23` or later is required.
Use [nvm](https://github.com/nvm-sh/nvm) instead of `apt`.

1. Install nvm. It adds `$NVM_DIR` to `.zshrc`

	```bash
	curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.42.0/install.sh | bash
	source ~/.zshrc
	```

2. Install node.js. `npm` is installed together

	```bash
	nvm install node   # latest version
	node --version
	```

3. Useful commands
	- `nvm list-remote` : show versions which can be installed
	- `nvm list` : show installed versions
	- `nvm install v24` : install a specific version

### 4. tree-sitter

nvim-treesitter (`main` branch) builds parsers with the `tree-sitter` CLI, `0.25.0` or later.

```bash
curl -LO https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz
gunzip tree-sitter-linux-x64.gz
install -m 755 tree-sitter-linux-x64 ~/.local/bin/tree-sitter
tree-sitter --version
```

If it fails with an error like `GLIBC_2.xx not found`, build it with [rustup](https://rustup.rs/) instead.

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env
rm -f ~/.local/bin/tree-sitter   # remove the one which doesn't work
cargo install --locked tree-sitter-cli
```

### 5. Tools for plugins

Install only what you need. The other plugins work without them.

1. [yazi](https://github.com/sxyazi/yazi) (yazi.nvim) : file explorer. `oil.nvim` is used only on Windows

	```bash
	curl -LO https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-musl.zip
	unzip yazi-x86_64-unknown-linux-musl.zip
	install -m 755 yazi-x86_64-unknown-linux-musl/{ya,yazi} ~/.local/bin/
	```

2. [gitui](https://github.com/gitui-org/gitui) (gitui.nvim) : git client

	```bash
	curl -LO https://github.com/gitui-org/gitui/releases/latest/download/gitui-linux-x86_64.tar.gz
	tar -C ~/.local/bin -xzf gitui-linux-x86_64.tar.gz
	```

3. [gh](https://cli.github.com/) (blink-cmp-git) : completion of github issues and PRs
	- Follow the [official guide](https://github.com/cli/cli/blob/trunk/docs/install_linux.md), because the `apt` version is old
	- Log in once after installation : `gh auth login`
4. [deno](https://github.com/denoland/deno) (peek.nvim) : markdown preview

	```bash
	curl -fsSL https://deno.land/install.sh | sh
	```

	- The browser is set to `brave` in `plugins/lsp/markdown.lua`. Change `app` if you use another one
5. [uv](https://github.com/astral-sh/uv) (uv.nvim, nvim-dap) : python project manager

	```bash
	curl -LsSf https://astral.sh/uv/install.sh | sh
	```

### 6. Python provider

`vim.g.python3_host_prog` is set to `~/.config/.Nvim_venv/bin/python` in `core/options.lua`.

```bash
# create a venv only for neovim
python3 -m venv ~/.config/.Nvim_venv
# install pynvim into the venv (activation is not needed)
~/.config/.Nvim_venv/bin/pip install pynvim
```

If you want to run nvim with the packages of a project venv, activate that venv before starting nvim.

### 7. Mason packages and first start

These are the same as [Mason packages](#4-mason-packages) and [First start](#6-first-start) for Windows,
but clone this repository to `~/.config/nvim`.

> [!NOTE]
> Some paths in `core/paths.lua` are only for Windows. Change them if you need these features on Linux.
> - `debugpy_python` : python debugging. It is `venv/bin/python` on Linux, not `venv/Scripts/pythonw.exe`
> - `check_matlab_dir()` : MATLAB install path. An error message is shown at startup if no path is found

## Directory structure

```
init.lua                    entry point
lua/jaehak/core/            options, keymaps, autocmds, LSP, statusline
lua/jaehak/core/paths.lua   machine-specific paths
lua/jaehak/lazy_manager.lua list of enabled plugin files
lua/jaehak/plugins/         plugin specs
after/indent/               custom indent (matlab, python)
after/queries/              treesitter queries (cmake, latex, matlab)
queries/LuaSnip/            snippets (lua, markdown, matlab, tex)
queries/latex/              treesitter highlights for latex
queries/dictionary/         word list for completion
queries/ruff/ruff.toml      ruff config
spell/                      custom spell words
```

- A new plugin file must be added to `lua/jaehak/lazy_manager.lua`. It isn't imported automatically.
- See [Custom queries, indent and snippets](#custom-queries-indent-and-snippets) for `after/`, `queries/` and `spell/`.


## Custom queries, indent and snippets

Everything below is loaded from this repository. Nothing has to be copied to `nvim-data`.

| Path                               | Loaded by                            | How to add a new one                                  |
| ---------------------------------- | ------------------------------------ | ----------------------------------------------------- |
| `after/queries/<lang>/<query>.scm` | neovim treesitter (runtimepath)      | add a file                                            |
| `queries/<lang>/<query>.scm`       | neovim treesitter (runtimepath)      | add a file                                            |
| `after/indent/<filetype>.lua`      | neovim, after the default indent     | add a file                                            |
| `queries/LuaSnip/<filetype>.lua`   | `plugins/lsp/luasnip.lua`            | add a file, and check `sources` of blink.cmp          |
| `queries/dictionary/*.txt`         | `plugins/lsp/blink-cmp.lua`          | add a file, and add its path to `datword.opts.paths`  |
| `queries/ruff/ruff.toml`           | `core/paths.lua` (`lsp.ruff`)        | edit the file                                         |
| `spell/en.utf-8.add`               | neovim spell checker                 | press `zg` on a word                                  |

> [!NOTE]
> `<lang>` is the name of a treesitter parser, not a filetype. For example, `tex` files use `latex`.
> Only `<lang>` directories in `queries/` are treesitter queries. `LuaSnip`, `dictionary` and `ruff` are data of plugins and tools.

### 1. Treesitter highlights

| File                                 | Type    | Description                                                                                       |
| ------------------------------------ | ------- | ------------------------------------------------------------------------------------------------- |
| `after/queries/cmake/highlights.scm` | extend  | highlight options such as `GLOB`, `CACHE`, `PUBLIC`, `STATIC`, `PROPERTIES` as `@keyword`         |
| `queries/latex/highlights.scm`       | replace | replace the query of nvim-treesitter. `@math.label` is added to color the names of math environments |

#### queries/latex/highlights.scm

Its behavior is different with `after/queries/latex/*.scm`. In `after/` directory with using `; extends`, the query adds the query to original contents.
We removed some rules in original query so it needs to replace the all query.
Use `queries/latex` instead of `after/` for `highlights.scm`

#### The way to check treesitter query

There are two ways to customize a query.

- **Extend** : Write `; extends` at the first line and put the file in `after/queries/<lang>/`. The patterns are added to the original query
- **Replace** : Put the file in `queries/<lang>/` without `; extends`. Only this file is used instead of the original query,
  so updates of nvim-treesitter are not applied to it

The colors of latex groups like `@math.label.latex` are set in `plugins/lsp/latex.lua`.

To write and check a query :

1. `:InspectTree` : show the syntax tree and node names of the current buffer
2. `:EditQuery` : test a query on the current buffer
3. `:Inspect` : show the highlight groups under the cursor
4. Check which files are loaded

	```vim
	:lua vim.print(vim.treesitter.query.get_files('latex', 'highlights'))
	```

### 2. Rainbow delimiters

These are queries for [rainbow-delimiters.nvim](https://github.com/HiPhish/rainbow-delimiters.nvim), which is configured in `plugins/lsp/autoclose.lua`.

| File                                            | Description                                                              |
| ----------------------------------------------- | ------------------------------------------------------------------------ |
| `after/queries/matlab/rainbow-delimiters.scm`   | brackets of matlab : `()`, `[]`, `{}`                                    |
| `after/queries/latex/rainbow-delimiters-my.scm` | custom query for latex : `{}`, `[]`, `$ $`, `\( \)`, `\[ \]` and so on    |

To add a language :

1. Create `after/queries/<lang>/rainbow-delimiters.scm`. It is used automatically, because it is the default query name
2. If you use another file name, add it to the `query` field in `plugins/lsp/autoclose.lua`

	```lua
	query = {
		[''] = 'rainbow-delimiters',
		latex = 'rainbow-delimiters-my', -- file name without .scm
	},
	```

A pattern needs three captures : `@container` (whole node), `@delimiter` (brackets) and `@sentinel` (last bracket).

```query
(matrix
  "[" @delimiter
  "]" @delimiter @sentinel) @container
```

Rainbow delimiters are turned off for files over 5000 lines.

### 3. Indent

| File                      | Description                                                    |
| ------------------------- | -------------------------------------------------------------- |
| `after/indent/matlab.lua` | use treesitter indent of nvim-treesitter, set `formatoptions`  |
| `after/indent/python.lua` | use treesitter indent of nvim-treesitter, set `formatoptions`  |

- `formatoptions` is `jcroql`. The comment sign is inserted automatically by `<CR>`, `o` and `O`
- `after/indent/` is used to override the default indent files of neovim, which are loaded first
- `python.lua` also has its own indent function, `python_indent_user()`, but it isn't used now.
  To use it, replace the last line of the file with the commented `indentexpr` line above it

To add a filetype, create `after/indent/<filetype>.lua`. The language needs an `indents.scm` query in nvim-treesitter.

```lua
vim.opt_local.indentexpr = function()
	return require('nvim-treesitter').indentexpr()
end
```

### 4. Snippets

Snippets are written in lua for [LuaSnip](https://github.com/L3MON4D3/LuaSnip). The file name is the filetype.
They are located in `queries/LuaSnip/*.lua`.

| File           | Snippets (type the trigger and select)               | Auto snippets (expanded immediately) |
| -------------- | ---------------------------------------------------- | ------------------------------------ |
| `lua.lua`      |                                                      | functions (`fun#e`, `fun#i`, `fun#c`) |
| `markdown.lua` | `details`                                            | code block, callout                  |
| `matlab.lua`   | `function`, `for`, `while`, `if`, `plot`, `find` ... | docstring titles (`%%%`, `%%/`)      |
| `tex.lua`      | fractions, matrices, symbols of motor equations ...  | `\[`, `\{`, `\(`                     |

To add a filetype :

1. Create `<filetype>.lua`. It must return two tables

	```lua
	local ls = require('luasnip')
	local s, t, i = ls.snippet, ls.text_node, ls.insert_node
	local snippets, autosnippets = {}, {}

	table.insert(snippets, s({ trig = 'main', desc = 'main guard' }, {
		t({ 'if __name__ == "__main__":', '\t' }), i(0),
	}))

	return snippets, autosnippets
	```

2. If the filetype is in `sources.per_filetype` of `plugins/lsp/blink-cmp.lua`, add `'snippets'` to its list.
   Otherwise the snippets aren't shown in the completion menu. Auto snippets work without it

### 5. Dictionary and spell

- `queries/dictionary/google-10000-english-usa.txt` : word list for blink-cmp-dat-word. One word per line.
  It is used in markdown, text, gitcommit and comments
- `spell/en.utf-8.add` : words which aren't treated as misspelled
	- `zg` : add the word under the cursor, `zug` : undo it
	- If you edit the file manually, update the `.spl` file

		```vim
		:exe 'mkspell! ' .. fnameescape(stdpath('config') .. '/spell/en.utf-8.add')
		```

### 6. Ruff

`queries/ruff/ruff.toml` is shared by the ruff LSP (`core/lsp.lua`) and the formatter (`plugins/lsp/formatter.lua`).

- line length : 120, quote style : single
- lint rules : `E`, `W`, `F`, `I001`. `F821` and `E501` are ignored

## Tips

### `:TSUpdate` does nothing

#### Cause

`:TSUpdate` reads `nvim-data/site/parser-info/<language>.revision` of all installed parsers to find outdated ones.
If this file is missing for even one parser, the whole update stops before it starts.
The error is raised in an async task, so it isn't displayed.
`build = ':TSUpdate'` of lazy.nvim fails for the same reason.

#### Solution

1. Reinstall the parsers which have no `.revision` file. `!` is required to force it, and it creates the file again.
   Wait until `Installed n/n languages` is shown

	```vim
	:TSInstall! luadoc luap luau
	:TSUpdate
	```
	`luadoc luap luau` is the case I met. This command lists the languages to reinstall
`:TSInstall!` is needed only for this recovery. Use `:TSUpdate` for usual updates.
