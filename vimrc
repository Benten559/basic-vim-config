" Basic .vimrc for C++ and Python Development
" Place this file in your home directory as ~/.vimrc

" ===== GENERAL SETTINGS =====
set nocompatible              " Disable Vi compatibility
set number                    " Show line numbers
set relativenumber           " Show relative line numbers
set showcmd                  " Show command in bottom bar
set cursorline              " Highlight current line
set wildmenu                " Visual autocomplete for command menu
set showmatch               " Highlight matching brackets
set incsearch               " Search as characters are entered
set hlsearch                " Highlight matches
set ignorecase              " Ignore case in searches
set smartcase               " Override ignorecase if search contains capitals
set backspace=indent,eol,start " Allow backspace over everything

" ===== INDENTATION AND FORMATTING =====
set autoindent              " Auto-indent new lines
set smartindent             " Smart indentation for C-like languages
set expandtab               " Use spaces instead of tabs
set tabstop=4               " Number of visual spaces per TAB
set softtabstop=4           " Number of spaces in tab when editing
set shiftwidth=4            " Number of spaces to use for autoindent
set wrap                    " Wrap long lines
set textwidth=80            " Wrap text at 80 characters

" ===== SYNTAX AND COLORS =====
syntax enable               " Enable syntax highlighting
set background=dark         " Dark background
colorscheme desert          " Color scheme (you can change this)

" ===== FILE TYPE SPECIFIC SETTINGS =====
" C++ specific settings
autocmd FileType cpp setlocal tabstop=2 shiftwidth=2 softtabstop=2
autocmd FileType cpp setlocal commentstring=//\ %s

" Python specific settings
autocmd FileType python setlocal tabstop=4 shiftwidth=4 softtabstop=4
autocmd FileType python setlocal commentstring=#\ %s

" ===== USEFUL MAPPINGS =====
" Map jj to escape in insert mode
inoremap jj <Esc>

" Clear search highlighting with Ctrl+L
nnoremap <C-L> :nohl<CR><C-L>

" Quick save with Ctrl+S
nnoremap <C-S> :w<CR>
inoremap <C-S> <Esc>:w<CR>

" Navigate between windows with Ctrl+hjkl
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" ===== PROGRAMMING FEATURES =====
" Enable filetype detection and plugins
filetype plugin indent on

" Auto-completion for brackets and quotes
inoremap ( ()<Left>
inoremap [ []<Left>
inoremap { {}<Left>
inoremap " ""<Left>
inoremap ' ''<Left>

" ===== COMPILATION SHORTCUTS =====
" Compile and run C++ (F5)
autocmd FileType cpp nnoremap <F5> :w<CR>:!g++ -std=c++17 -Wall -g % -o %< && ./%<<CR>

" Run Python (F5)
autocmd FileType python nnoremap <F5> :w<CR>:!python3 %<CR>

" Compile C++ without running (F6)
autocmd FileType cpp nnoremap <F6> :w<CR>:!g++ -std=c++17 -Wall -g % -o %<<CR>

" ===== MISCELLANEOUS =====
set ruler                   " Show cursor position
set laststatus=2           " Always show status line
set encoding=utf-8         " Use UTF-8 encoding
set autoread               " Auto-reload files changed outside vim
set hidden                 " Allow hidden buffers
set history=1000           " Increase command history
set undolevels=1000        " More undo levels

" Create backup and swap directories if they don't exist
if !isdirectory($HOME."/.vim/backup")
    call mkdir($HOME."/.vim/backup", "p")
endif
if !isdirectory($HOME."/.vim/swap")
    call mkdir($HOME."/.vim/swap", "p")
endif

" Store backup and swap files in dedicated directories
set backupdir=~/.vim/backup
set directory=~/.vim/swap
