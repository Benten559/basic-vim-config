" Vim config for C++, Python and Bash development.
" No plugins, no network: only what ships with Vim, plus whichever command-line
" tools happen to be installed (each one is optional and checked before use).
" Install: copy to ~/.vimrc. Works best on Vim 8.2+; Vim 9 recommended.

" ===== BASICS =====
set nocompatible
set encoding=utf-8
scriptencoding utf-8
filetype plugin indent on     " Must come before the FileType autocmds below
syntax enable

let mapleader = "\<Space>"

augroup vimrc
  autocmd!
augroup END

" Packages that ship with Vim (loaded only if present)
silent! packadd! matchit      " % jumps between if/else/endif, tags, etc.
silent! packadd! cfilter      " :Cfilter /pat/ to narrow the quickfix list
silent! packadd! editorconfig " Honour a project's .editorconfig
if has('terminal')
  silent! packadd! termdebug  " :Termdebug - gdb inside Vim
endif

" ===== UI =====
set number relativenumber
set cursorline
set showcmd
set showmatch
set ruler
set laststatus=2
set scrolloff=5 sidescrolloff=5
set display=lastline
set splitbelow splitright
set wrap linebreak
if exists('+breakindent')
  set breakindent
endif
set list listchars=tab:»\ ,trail:·,nbsp:+
set shortmess+=c
set belloff=all

set background=dark
silent! colorscheme desert

" Status line: file, flags, then filetype, encoding, position
set statusline=%<%f\ %h%m%r%=%{&filetype}\ \ %{&fileencoding!=''?&fileencoding:&encoding}\ \ %l:%c\ \ %P

" ===== SEARCH =====
set incsearch hlsearch
set ignorecase smartcase

" ===== EDITING =====
set backspace=indent,eol,start
set autoindent
set expandtab tabstop=4 softtabstop=4 shiftwidth=4
set shiftround
set nrformats-=octal
set textwidth=80              " Filetype plugins only auto-wrap comments, not code
set ttimeout ttimeoutlen=50   " Fast <Esc>
set foldmethod=indent foldlevelstart=99   " Folds available (za, zc, zR) but open

" ===== FILES, BUFFERS, UNDO =====
set hidden
set autoread
set fileformats=unix,dos
set history=1000
set undolevels=1000

for s:dir in ['backup', 'swap', 'undo']
  if !isdirectory($HOME . '/.vim/' . s:dir)
    call mkdir($HOME . '/.vim/' . s:dir, 'p')
  endif
endfor
set backupdir=~/.vim/backup//
set directory=~/.vim/swap//
if has('persistent_undo')
  set undodir=~/.vim/undo//
  set undofile                " Undo history survives closing the file
endif

" Reload files changed outside Vim (e.g. by git or a formatter)
autocmd vimrc FocusGained,BufEnter * silent! checktime

" Reopen files at the last cursor position
autocmd vimrc BufReadPost *
      \ if &filetype !~# 'commit' && line("'\"") >= 1 && line("'\"") <= line('$') |
      \   execute 'normal! g`"' |
      \ endif

" ===== FINDING THINGS =====
" :find <name> searches the whole tree below the working directory
set path=.,,**
set wildmenu wildmode=longest:full,full
set wildignore+=*.o,*.obj,*.a,*.so,*.pyc,*/__pycache__/*,*/.git/*,*/build/*,*/.venv/*
if exists('+wildoptions') && has('patch-8.2.4325')
  set wildoptions=pum
endif

" :grep uses ripgrep when installed, otherwise grep -r
if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case
  set grepformat=%f:%l:%c:%m
else
  set grepprg=grep\ -rnI\ --exclude-dir=.git\ --exclude-dir=build\ --exclude-dir=__pycache__\ --exclude-dir=.venv\ $*\ .
endif

" Open the quickfix list automatically after :make / :grep when it has results
autocmd vimrc QuickFixCmdPost [^l]* cwindow
autocmd vimrc QuickFixCmdPost l* lwindow

" Tags: looks for a tags file upward from the current file
set tags=./tags;,tags
if executable('ctags')
  command! MakeTags !ctags -R --exclude=.git --exclude=build --exclude=.venv .
endif

" ===== COMPLETION =====
" <C-n>/<C-p> keyword completion, <C-x><C-o> omni, <C-x><C-f> filenames
set complete-=i               " Scanning #includes is slow on big C++ projects
set completeopt=menuone,longest
set pumheight=15

" ===== FILE EXPLORER (netrw, built in) =====
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_winsize = 25

" ===== LANGUAGES =====
" C / C++
"   g0  public:/private: flush with class   N-s  no indent inside namespace
"   (0  align continuation lines with open paren   :0  case flush with switch
autocmd vimrc FileType c,cpp setlocal
      \ tabstop=2 softtabstop=2 shiftwidth=2 textwidth=80 colorcolumn=+1
      \ cindent cinoptions=g0,N-s,(0,:0,l1
      \ commentstring=//\ %s

" Python (PEP 8)
let g:python_indent = {'open_paren': 'shiftwidth()', 'continue': 'shiftwidth()',
      \ 'closed_paren_align_last_line': v:false}
let g:pyindent_open_paren = 'shiftwidth()'   " Same, for older Vims
let g:pyindent_continue = 'shiftwidth()'
let g:python_highlight_all = 1
autocmd vimrc FileType python setlocal
      \ tabstop=4 softtabstop=4 shiftwidth=4 textwidth=79 colorcolumn=+1
      \ commentstring=#\ %s

" Bash
let g:is_bash = 1             " Highlight .sh files as bash, not POSIX sh
autocmd vimrc FileType sh,bash setlocal
      \ tabstop=2 softtabstop=2 shiftwidth=2 textwidth=80 colorcolumn=+1
      \ commentstring=#\ %s

" Makefiles need real tabs
autocmd vimrc FileType make setlocal noexpandtab tabstop=8 shiftwidth=8 softtabstop=0

" ===== BUILD / RUN / CHECK / DEBUG / FORMAT =====
" F5          C/C++: build (CMake project, else g++ on this file)
"             Python / Bash: run this file
" F6          Check: Python and Bash lint/syntax check; C/C++ same as F5
" <leader>d   Debug: gdb (:Termdebug) / pdb / bash -x
" <leader>f   Format the file with clang-format / black / shfmt if installed
" Errors land in the quickfix list: ]q and [q to move between them.

let g:cmake_build_dir = get(g:, 'cmake_build_dir', 'build')

function! s:IsC() abort
  return &filetype =~# '^\(c\|cpp\)$'
endfunction

function! s:IsSh() abort
  return &filetype =~# '^\(sh\|bash\)$'
endfunction

" Quote a path for a makeprg (:make expands % and # itself)
function! s:MakeArg(path) abort
  return escape(shellescape(a:path), '%#')
endfunction

" Run makeprg/errorformat for this buffer and report the result
function! s:Make(makeprg, ...) abort
  update
  let &l:makeprg = a:makeprg
  if a:0
    let &l:errorformat = a:1
  endif
  make!
  if empty(filter(getqflist(), 'v:val.valid'))
    cclose
    echo 'OK: no errors'
  endif
endfunction

function! s:CppBuild() abort
  let l:found = findfile('CMakeLists.txt', escape(expand('%:p:h'), ' ,') . ';', -1)
  if empty(l:found)
    let l:compiler = &filetype ==# 'c' ? 'gcc -std=c11' : 'g++ -std=c++17'
    call s:Make(l:compiler . ' -Wall -Wextra -g %:S -o %:r:S')
    return
  endif
  " Topmost CMakeLists.txt is the project root
  let l:root = fnamemodify(l:found[-1], ':p:h')
  let l:build = l:root . '/' . g:cmake_build_dir
  let l:cmd = 'cmake --build ' . s:MakeArg(l:build)
  if !filereadable(l:build . '/CMakeCache.txt')
    let l:cmd = 'cmake -S ' . s:MakeArg(l:root) . ' -B ' . s:MakeArg(l:build)
          \ . ' -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON && ' . l:cmd
  endif
  call s:Make(l:cmd)
endfunction

" Run a command in a terminal split (or with :! if Vim has no terminal)
function! s:Term(argv) abort
  update
  if has('terminal')
    call term_start(a:argv, {'term_rows': 15})
  else
    execute '!' . join(map(copy(a:argv), 'shellescape(v:val, 1)'))
  endif
endfunction

function! s:Run() abort
  if s:IsC()
    call s:CppBuild()
  elseif &filetype ==# 'python'
    call s:Term(['python3', expand('%')])
  elseif s:IsSh()
    call s:Term(['bash', expand('%')])
  else
    echo 'F5: nothing to run for filetype "' . &filetype . '"'
  endif
endfunction

function! s:Check() abort
  if s:IsC()
    call s:CppBuild()
  elseif &filetype ==# 'python'
    if executable('flake8')
      call s:Make('flake8 %:S', '%f:%l:%c: %m')
    elseif executable('pyflakes')
      call s:Make('pyflakes %:S', '%f:%l:%c: %m,%f:%l: %m')
    else
      " Syntax check only, using nothing but python3
      call s:Make('python3 -c "import sys;f=sys.argv[1];'
            \ . 'sys.excepthook=lambda t,e,tb:print(''{}:{}:{}: {}: {}''.format('
            \ . 'getattr(e,''filename'',f),getattr(e,''lineno'',1) or 1,'
            \ . 'getattr(e,''offset'',1) or 1,t.__name__,getattr(e,''msg'',e)));'
            \ . 'compile(open(f,''rb'').read(),f,''exec'')" %:S',
            \ '%f:%l:%c: %m')
    endif
  elseif s:IsSh()
    if executable('shellcheck')
      call s:Make('shellcheck -f gcc %:S', '%f:%l:%c: %m')
    else
      call s:Make('bash -n %:S', '%f: line %l: %m')
    endif
  else
    echo 'F6: no checker for filetype "' . &filetype . '"'
  endif
endfunction

function! s:Debug() abort
  if s:IsC()
    if exists(':Termdebug') == 2
      " In gdb: file ./build/<program>, then run / break / next ...
      Termdebug
    else
      call s:Term(['gdb'])
    endif
  elseif &filetype ==# 'python'
    call s:Term(['python3', '-m', 'pdb', expand('%')])
  elseif s:IsSh()
    call s:Term(['bash', '-x', expand('%')])
  else
    echo 'No debugger for filetype "' . &filetype . '"'
  endif
endfunction

function! s:Format() abort
  if s:IsC() && executable('clang-format')
    " --assume-filename lets clang-format find the project's .clang-format
    let l:cmd = 'clang-format --assume-filename=' . shellescape(expand('%:p'), 1)
  elseif &filetype ==# 'python' && executable('black')
    let l:cmd = 'black -q -'
  elseif &filetype ==# 'python' && executable('ruff')
    let l:cmd = 'ruff format -'
  elseif s:IsSh() && executable('shfmt')
    let l:cmd = 'shfmt -i ' . shiftwidth()
  else
    echo 'No formatter installed for filetype "' . &filetype . '"'
    return
  endif
  let l:view = winsaveview()
  silent execute '%!' . l:cmd
  if v:shell_error
    silent undo
    echohl ErrorMsg | echo 'Formatter failed: ' . l:cmd | echohl None
  endif
  call winrestview(l:view)
endfunction

nnoremap <silent> <F5> :call <SID>Run()<CR>
nnoremap <silent> <F6> :call <SID>Check()<CR>
nnoremap <silent> <leader>d :call <SID>Debug()<CR>
nnoremap <silent> <leader>f :call <SID>Format()<CR>

" ===== C++: SWITCH HEADER / SOURCE =====
function! s:SwitchSourceHeader() abort
  let l:name = expand('%:t:r')
  let l:exts = expand('%:e') =~? '^h\(h\|pp\|xx\)\=$'
        \ ? ['cpp', 'cc', 'cxx', 'c'] : ['h', 'hpp', 'hh', 'hxx']
  let l:here = escape(expand('%:p:h'), ' ,')
  for l:ext in l:exts
    let l:file = findfile(l:name . '.' . l:ext, l:here . ',' . &path)
    if !empty(l:file)
      execute 'edit' fnameescape(l:file)
      return
    endif
  endfor
  echo 'No counterpart found for ' . expand('%:t')
endfunction
nnoremap <silent> <leader>a :call <SID>SwitchSourceHeader()<CR>

" ===== COMMENTING =====
" gcc toggles the current line, gc toggles a visual selection
function! s:ToggleComment(first, last) abort
  let l:parts = split(&commentstring =~# '%s' ? &commentstring : '# %s', '%s', 1)
  let l:open = substitute(l:parts[0], '\s*$', '', '')
  let l:close = substitute(l:parts[1], '^\s*', '', '')
  let l:lines = getline(a:first, a:last)
  let l:indent = -1
  let l:all_commented = 1
  for l:line in l:lines
    if l:line !~# '\S'
      continue
    endif
    let l:ind = len(matchstr(l:line, '^\s*'))
    let l:indent = l:indent < 0 ? l:ind : min([l:indent, l:ind])
    if stridx(l:line, l:open) != l:ind
      let l:all_commented = 0
    endif
  endfor
  if l:indent < 0
    return
  endif
  let l:out = []
  for l:line in l:lines
    if l:line !~# '\S'
      call add(l:out, l:line)
    elseif l:all_commented
      let l:at = stridx(l:line, l:open)
      let l:rest = substitute(strpart(l:line, l:at + len(l:open)), '^ ', '', '')
      if !empty(l:close)
        let l:rest = substitute(l:rest, '\V\s\*' . escape(l:close, '\') . '\s\*\$', '', '')
      endif
      call add(l:out, strpart(l:line, 0, l:at) . l:rest)
    else
      call add(l:out, strpart(l:line, 0, l:indent) . l:open . ' '
            \ . strpart(l:line, l:indent) . (empty(l:close) ? '' : ' ' . l:close))
    endif
  endfor
  call setline(a:first, l:out)
endfunction
command! -range CommentToggle call s:ToggleComment(<line1>, <line2>)
nnoremap <silent> gcc :CommentToggle<CR>
xnoremap <silent> gc :CommentToggle<CR>

" ===== MAPPINGS =====
inoremap jj <Esc>

" Clear search highlight
nnoremap <silent> <leader><Space> :nohlsearch<CR>

" Save with Ctrl+S (add `stty -ixon` to ~/.bashrc if it freezes the terminal)
nnoremap <C-s> :update<CR>
inoremap <C-s> <Esc>:update<CR>

" Move between windows with Ctrl+hjkl. Inside tmux, at the edge of Vim the
" same keys move on to the neighbouring tmux pane (pairs with tmux.conf).
function! s:Navigate(dir) abort
  let l:win = winnr()
  execute 'wincmd ' . a:dir
  if winnr() == l:win && !empty($TMUX)
    call system('tmux select-pane -' . tr(a:dir, 'hjkl', 'LDUR'))
  endif
endfunction
nnoremap <silent> <C-h> :call <SID>Navigate('h')<CR>
nnoremap <silent> <C-j> :call <SID>Navigate('j')<CR>
nnoremap <silent> <C-k> :call <SID>Navigate('k')<CR>
nnoremap <silent> <C-l> :call <SID>Navigate('l')<CR>

" Buffers and quickfix
nnoremap <leader>b :ls<CR>:buffer<Space>
nnoremap <silent> ]b :bnext<CR>
nnoremap <silent> [b :bprevious<CR>
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> [q :cprevious<CR>
nnoremap <silent> <leader>q :cwindow<CR>

" Find a file by name anywhere below the working directory
nnoremap <leader>o :find<Space>

" Search the project for the word under the cursor
nnoremap <silent> <leader>g :silent grep! -w <C-r><C-w><CR>:redraw!<CR>

" File explorer
nnoremap <silent> <leader>e :Lexplore<CR>

" Terminal: open below; Esc Esc to get back to Normal mode
if has('terminal')
  nnoremap <silent> <leader>t :terminal ++rows=15<CR>
  tnoremap <Esc><Esc> <C-\><C-n>
endif

" Keep the selection when indenting in visual mode
xnoremap < <gv
xnoremap > >gv

" Strip trailing whitespace without moving the cursor
command! StripTrailing let s:v = winsaveview() | keeppatterns %s/\s\+$//e | call winrestview(s:v)
nnoremap <silent> <leader>w :StripTrailing<CR>

" ===== CHEAT SHEET =====
" <leader>? (Space ?) or :Cheatsheet shows every shortcut this file sets up.
" In the popup: j/k or arrows to scroll, any other key closes it.
let s:cheatsheet = [
      \ 'BUILD, RUN, CHECK',
      \ '  F5              C/C++: build (CMake, else g++)   Python/Bash: run',
      \ '  F6              Check: flake8/pyflakes/syntax, shellcheck/bash -n',
      \ '  Space d         Debug: gdb (:Termdebug) / pdb / bash -x',
      \ '  Space f         Format: clang-format / black / ruff / shfmt',
      \ '  ]q  [q          Next / previous error',
      \ '  Space q         Open the error (quickfix) list',
      \ '  :Cfilter /pat/  Keep only matching errors',
      \ '',
      \ 'C++',
      \ '  Space a         Switch between header and source',
      \ '  :MakeTags       Build a tags file (if ctags is installed)',
      \ '  Ctrl-]  Ctrl-t  Jump to definition / jump back (needs tags)',
      \ '',
      \ 'FINDING THINGS',
      \ '  Space o         :find a file by name below the working dir',
      \ '  Space g         Search the project for the word under cursor',
      \ '  :grep pat       Search the project (rg or grep)',
      \ '  Space Space     Clear search highlight',
      \ '',
      \ 'EDITING',
      \ '  gcc             Comment / uncomment line',
      \ '  gc              Comment / uncomment selection (visual mode)',
      \ '  < >             Indent selection, keeping it selected',
      \ '  Space w         Strip trailing whitespace',
      \ '  jj              Leave Insert mode',
      \ '  Ctrl-s          Save',
      \ '  Ctrl-n Ctrl-p   Complete word (Insert mode)',
      \ '  Ctrl-x Ctrl-f   Complete file name (Insert mode)',
      \ '  za  zR  zM      Toggle fold / open all / close all',
      \ '  %               Jump to matching bracket, if/else/endif',
      \ '',
      \ 'WINDOWS, BUFFERS, FILES',
      \ '  Ctrl-h/j/k/l    Move between splits (and tmux panes)',
      \ '  Space b         List buffers and pick one',
      \ '  ]b  [b          Next / previous buffer',
      \ '  Space e         File explorer (netrw)',
      \ '  Space t         Terminal below; Esc Esc back to Normal mode',
      \ '',
      \ 'HELP',
      \ '  Space ?         This cheat sheet',
      \ ]

function! s:CheatsheetFilter(id, key) abort
  let l:first = get(popup_getoptions(a:id), 'firstline', 1)
  let l:max = max([1, len(s:cheatsheet) - popup_getpos(a:id).core_height + 1])
  if a:key =~# '^\(j\|\<Down>\|\<C-e>\)$'
    call popup_setoptions(a:id, {'firstline': min([l:first + 1, l:max])})
  elseif a:key =~# '^\(k\|\<Up>\|\<C-y>\)$'
    call popup_setoptions(a:id, {'firstline': max([l:first - 1, 1])})
  elseif a:key ==# "\<C-d>" || a:key ==# "\<PageDown>"
    call popup_setoptions(a:id, {'firstline': min([l:first + 10, l:max])})
  elseif a:key ==# "\<C-u>" || a:key ==# "\<PageUp>"
    call popup_setoptions(a:id, {'firstline': max([l:first - 10, 1])})
  else
    call popup_close(a:id)
  endif
  return 1
endfunction

function! s:Cheatsheet() abort
  if exists('*popup_create')
    let l:id = popup_create(s:cheatsheet, {
          \ 'title': ' Shortcuts  (j/k scroll, any other key closes) ',
          \ 'pos': 'center',
          \ 'padding': [0, 1, 0, 1],
          \ 'border': [],
          \ 'borderchars': ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
          \ 'borderhighlight': ['Title'],
          \ 'highlight': 'Normal',
          \ 'maxheight': &lines - 6,
          \ 'scrollbar': 1,
          \ 'mapping': 0,
          \ 'filter': function('s:CheatsheetFilter'),
          \ })
    call win_execute(l:id, 'syntax match CheatHead /^\u.*$/')
    call win_execute(l:id, 'syntax match CheatKey /^  .\{15}/')
    call win_execute(l:id, 'highlight default link CheatHead Title')
    call win_execute(l:id, 'highlight default link CheatKey Identifier')
  else
    " Older Vim: show it in a scratch split instead (q to close)
    botright new
    call setline(1, s:cheatsheet)
    setlocal buftype=nofile bufhidden=wipe noswapfile nomodifiable nonumber norelativenumber
    execute 'resize' min([len(s:cheatsheet), &lines / 2])
    nnoremap <buffer> <silent> q :close<CR>
  endif
endfunction

command! Cheatsheet call s:Cheatsheet()
nnoremap <silent> <leader>? :call <SID>Cheatsheet()<CR>
