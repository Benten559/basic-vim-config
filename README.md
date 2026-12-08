# basic-vim-config

A single-file Vim config for C++, Python and Bash development. It uses no
plugins and needs no network, so it works on air-gapped machines: copy `vimrc`
to `~/.vimrc` and you're done.

It uses only what ships with Vim (matchit, cfilter, editorconfig, termdebug,
netrw). External tools are optional: each is used only if it is installed,
with a built-in fallback otherwise.

| Task          | C / C++                                       | Python                          | Bash                    |
|---------------|-----------------------------------------------|---------------------------------|-------------------------|
| `F5`          | Build: CMake project, else `g++` on the file  | Run with `python3`              | Run with `bash`         |
| `F6`          | Same as `F5`                                  | `flake8` › `pyflakes` › syntax check | `shellcheck` › `bash -n` |
| `<Space>d`    | `gdb` via `:Termdebug`                        | `pdb`                           | `bash -x`               |
| `<Space>f`    | `clang-format` (uses your `.clang-format`)    | `black` › `ruff format`         | `shfmt`                 |

Build and check errors go into the quickfix list, which opens by itself when
there are errors.

**CMake:** `F5` finds the top-level `CMakeLists.txt` above the current file.
The first time, it sets up `<root>/build` as a Debug build and writes
`compile_commands.json`. After that it runs `cmake --build`. To use a different
folder, put `let g:cmake_build_dir = 'build-debug'` in your vimrc.

## Keys

Leader is `Space`.

| Key                 | Action                                              |
|---------------------|-----------------------------------------------------|
| `Space ?`           | Popup cheat sheet of all these shortcuts (`:Cheatsheet`) |
| `]q` / `[q`         | Next / previous error                               |
| `Space q`           | Open the quickfix list                              |
| `Space g`           | Search the project for the word under the cursor    |
| `Space o`           | `:find` a file anywhere below the working directory |
| `Space a`           | Switch between a C++ header and its source file     |
| `gcc` / `gc`        | Comment or uncomment a line / visual selection      |
| `Space e`           | File explorer (netrw)                               |
| `Space t`           | Terminal below; `Esc Esc` back to Normal mode       |
| `Space b`           | List buffers and pick one; `]b` / `[b` next / prev  |
| `Space Space`       | Clear search highlight                              |
| `Space w`           | Strip trailing whitespace                           |
| `Ctrl-h/j/k/l`      | Move between windows                                |
| `Ctrl-s`            | Save                                                |
| `jj`                | Leave Insert mode                                   |

## Other behaviour

- Undo history is kept across sessions (`~/.vim/undo`).
- Files reopen at the last cursor position.
- `:grep` uses `rg` if it is installed, otherwise `grep -r`. Both skip `.git`, `build` and `.venv`.
- `:MakeTags` builds a tags file when `ctags` is installed; then use `Ctrl-]` to jump to a definition.
- `:Cfilter /pattern/` narrows the quickfix list.

If `Ctrl-s` freezes your terminal, add `stty -ixon` to `~/.bashrc`.

# tmux

`tmux.conf` is the matching tmux setup (tmux 3.2+). Copy it to `~/.tmux.conf`
and reload with `prefix r`. The prefix stays the default, `Ctrl-b`.

**Ctrl-h/j/k/l moves between panes without the prefix, and works across Vim and
tmux:** in Vim it moves between Vim splits, and at Vim's edge it carries on into
the next tmux pane. Because tmux takes these keys, use `prefix Ctrl-l` to clear
the shell screen and `prefix Ctrl-k` to delete to the end of the line.

| Key (after prefix)  | Action                                                |
|---------------------|-------------------------------------------------------|
| `?`                 | Shortcuts menu: lists these keys, and runs one when you press its key or click it |
| `\|` / `-`          | Split side by side / top and bottom                   |
| `\` / `_`           | Full-height split on the right / full-width at bottom |
| `T`                 | Small terminal (25% high) below, for builds and tests |
| `h/j/k/l`           | Move between panes                                    |
| `H/J/K/L`           | Resize (hold to repeat); `Alt+arrows` work without the prefix |
| `z`                 | Zoom pane to full window and back                     |
| `E`                 | Make all panes the same size                          |
| `Space`             | Cycle layouts                                         |
| `<` / `>`           | Swap pane with previous / next                        |
| `!` / `@`           | Move pane to its own window / bring a pane here       |
| `S`                 | Type into all panes at once (toggle)                  |
| `g`                 | Floating scratch shell in the current directory       |
| `c`, `Tab`          | New window / last window; `Shift+Left/Right` switch without prefix |
| `[`, `v`, `y`       | Copy mode: select with vi keys, copy to system clipboard |
| `r`                 | Reload config                                         |

New panes and windows open in the current pane's directory. When a window is
split, each pane gets a title line with its number, command and directory. The
status bar is at the top and shows `PREFIX`, `ZOOM` and `SYNC` when those modes
are on.
