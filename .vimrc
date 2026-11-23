" ==============================================================================
" Plugins (vim-plug)
" ==============================================================================
call plug#begin('~/.vim/plugged')

" Vim Core / UI / Utility
Plug 'ervandew/supertab'                " Insert mode completions with Tab
Plug 'Shougo/unite.vim'                 " Unite and create user interfaces
Plug 'Shougo/vimfiler.vim'              " File explorer implemented in Vim script
Plug 'Shougo/vimproc.vim', {'do': 'make'} " Interactive command execution in Vim
Plug 'morhetz/gruvbox'                  " Retro groove color scheme
Plug 'dense-analysis/ale'               " Async linting / fixing / LSP support
Plug 'tpope/vim-surround'               " Quoting/parenthesizing made simple
Plug 'tyru/open-browser.vim'            " Open URI with browser from Vim
Plug 'tomtom/tcomment_vim'              " Universal comment plugin
Plug 'ConradIrwin/vim-bracketed-paste'  " Transparent pasting into Vim
Plug 'vim-scripts/grep.vim'             " Integrate grep-like search tools
Plug 'mattn/jvgrep'                     " Grep for Japanese encodings
Plug 'vlime/vlime', {'rtp': 'vim/'}     " Common Lisp dev environment

" Python
Plug 'davidhalter/jedi-vim'             " Python autocompletion library
Plug 'brentyi/isort.vim'                " Async isort plugin
Plug 'Yggdroot/indentLine'              " Display indentation levels with thin lines

" Web / Svelte
Plug 'othree/html5.vim'
Plug 'pangloss/vim-javascript'

" Others
Plug 'justmao945/vim-clang'             " C/C++ completion with clang
Plug 'tpope/vim-fugitive'               " Git integration
Plug 'rust-lang/rust.vim'               " Rust support
Plug 'github/copilot.vim'               " GitHub Copilot
Plug 'godlygeek/tabular'                " Text alignment (Markdown tables, etc.)
Plug 'editorconfig/editorconfig-vim'    " EditorConfig support

call plug#end()

" ==============================================================================
" Basic Settings
" ==============================================================================
syntax enable
filetype plugin indent on

" Leader key
" let mapleader = ","

set number
set expandtab
set softtabstop=4
set shiftwidth=4
set langmenu=en_US.UTF-8
language messages en_US.UTF-8
set backspace=indent,eol,start
set smartindent
set wildmenu
set wildmode=full
set history=200
set clipboard+=unnamed

" Encoding
set encoding=utf-8
set fileencodings=ucs-bom,utf-8,cp932,euc-jp,iso-2022-jp,latin1

" Color scheme
colorscheme gruvbox
set background=dark

" ==============================================================================
" Key Mappings
" ==============================================================================
" Python execution & formatting
nmap <C-S-f> :!python %<Return>
nnoremap <S-f> :ALEFix<CR>

" Tab
nmap te :tabedit<Return>
nmap tl :Unite tab<Return>
nmap <S-Tab> :tabprev<Return>
nmap <Tab> :tabnext<Return>

" Split window
nmap ss :split<Return><C-w>w
nmap sv :vsplit<Return><C-w>w

" Move window
nmap <Space> <C-w>w
map s<left> <C-w>h
map s<up> <C-w>k
map s<down> <C-w>j
map s<right> <C-w>l
map sh <C-w>h
map sk <C-w>k
map sj <C-w>j
map sl <C-w>l

" Resize window
nmap <C-w><left> <C-w><
nmap <C-w><right> <C-w>>
nmap <C-w><up> <C-w>+
nmap <C-w><down> <C-w>-

" ==============================================================================
" Plugin Settings
" ==============================================================================
" SuperTab
let g:SuperTabContextDefaultCompletionType = "context"
let g:SuperTabDefaultCompletionType = "<c-n>"

" VimFiler
nmap sf :VimFilerBufferDir<Return>
nmap sF :VimFilerExplorer -find<Return>
nmap sb :Unite buffer<Return>
let g:vimfiler_as_default_explorer = 1
let g:vimfiler_safe_mode_by_default = 0
let g:vimfiler_enable_auto_cd = 0
let g:vimfiler_tree_leaf_icon = ''
let g:vimfiler_tree_opened_icon = '▾'
let g:vimfiler_tree_closed_icon = '▸'
let g:vimfiler_marked_file_icon = '✓'

" ALE
nmap <C-p> <Plug>(ale_previous_wrap)
nmap <C-n> <Plug>(ale_next_wrap)
let g:ale_linters = {
\   'python': ['flake8', 'mypy'],
\}
let g:ale_python_flake8_executable = 'flake8'
let g:ale_python_flake8_options = '--ignore=E501'

let g:lightline = {
\   'active': {
\     'left': [
\       ['mode', 'paste'],
\       ['readonly', 'filename', 'modified', 'ale'],
\     ]
\   },
\   'component_function': {
\     'ale': 'ALEGetStatusLine'
\   }
\}

" open-browser.vim
let g:netrw_nogx = 1 " disable netrw's gx mapping
nmap gx <Plug>(openbrowser-smart-search)
vmap gx <Plug>(openbrowser-smart-search)

" Rgrep / jvgrep
nmap gr :Rgrep<CR>
let Grep_Skip_Dirs = '.svn .git'
let Grep_Default_Options = '-I'
let Grep_Skip_Files = '*.bak *~'
if executable('jvgrep')
  set grepprg=jvgrep
endif

" vim-clang
let g:clang_c_options = '-std=c14'
let g:clang_cpp_options = '-std=c++1z -stdlib=libc++ --pedantic-errors'

" vim-fugitive
cnoreabbrev gopen Gbrowse

" ==============================================================================
" leaf (Markdown Preview)
" ==============================================================================
nnoremap <Leader>md :vertical botright terminal leaf -w "%"<CR>

" ==============================================================================
" Local Configuration
" ==============================================================================
if filereadable(expand('~/dotfiles/local/vimrc'))
  source ~/dotfiles/local/vimrc
endif
