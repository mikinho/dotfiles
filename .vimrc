" .vimrc

" General
set nocompatible
set encoding=utf-8
set fileencoding=utf-8
set fileformat=unix
set backspace=indent,eol,start

" Indentation (4 spaces, no tabs)
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
set autoindent
set smartindent

" Display
set number
set ruler
set showcmd
set showmatch
set laststatus=2
set wildmenu
set wildmode=longest:full,full
set scrolloff=3

" Search
set incsearch
set hlsearch
set ignorecase
set smartcase

" Performance
set lazyredraw
set ttyfast

" Files
set nobackup
set writebackup
set autoread

" Only store recovery data in real, private directories outside projects.
function! s:PrivateDirectory(path) abort
    if !isdirectory(a:path)
        silent! call mkdir(a:path, 'p', 0700)
    endif
    return getftype(a:path) ==# 'dir' && getfperm(a:path) ==# 'rwx------'
endfunction

if s:PrivateDirectory(expand('~/.vim/swap'))
    set directory=~/.vim/swap// swapfile
else
    set noswapfile
endif
if has('persistent_undo') && s:PrivateDirectory(expand('~/.vim/undo'))
    set undodir=~/.vim/undo// undofile
endif

" Colors
syntax enable
set background=dark
if &t_Co >= 256
    set termguicolors
endif

" Whitespace visibility
set list
set listchars=tab:»·,trail:·,nbsp:·

filetype plugin indent on

function! s:RestoreCursor() abort
    let last = line("'\"")
    if &buftype ==# '' && last > 0 && last <= line('$')
        normal! g`"
    endif
endfunction

augroup dotfiles
    autocmd!
    autocmd FileType make setlocal noexpandtab
    autocmd BufReadPost * call <SID>RestoreCursor()
augroup END
