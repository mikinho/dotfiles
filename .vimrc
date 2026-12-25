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
" Keep recovery data out of projects. Never use a shared or linked directory.
for s:kind in ['swap', 'undo']
    let s:dir = expand('~/.vim/' . s:kind)
    if !isdirectory(s:dir)
        silent! call mkdir(s:dir, 'p', 0700)
    endif
    if getftype(s:dir) ==# 'dir' && getfperm(s:dir) ==# 'rwx------'
        if s:kind ==# 'swap'
            let &directory = s:dir . '//'
            set swapfile
        elseif has('persistent_undo')
            let &undodir = s:dir . '//'
            set undofile
        endif
    elseif s:kind ==# 'swap'
        set noswapfile
    endif
endfor
set autoread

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

" Limit automatic edits to code. Preserve the cursor and last search.
function! s:TrimCode() abort
    if &binary || !&modifiable || &buftype !=# ''
        return
    endif
    let view = winsaveview()
    try
        silent! keepjumps keeppatterns %s/\s\+$//e
    finally
        call winrestview(view)
    endtry
endfunction

augroup dotfiles
    autocmd!
    autocmd FileType make setlocal noexpandtab
    autocmd BufWritePre *.js,*.mjs,*.cjs,*.ts,*.css,*.scss,*.py,*.c,*.h,*.cpp,*.sh call <SID>TrimCode()
    autocmd BufReadPost * if &buftype ==# '' && line("'\"") > 0 && line("'\"") <= line('$') |
                \ execute "normal! g`\"" | endif
augroup END
