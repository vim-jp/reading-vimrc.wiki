augroup hogehoge
    autocmd!
    autocmd CursorHold,CursorHoldI * setlocal cursorline | echomsg 'cursolhold'
augroup END

function! s:foo()
    echomsg getchar()
    return ''
endfunction

nnoremap <expr>f <SID>foo()
nnoremap <silent> F :call <SID>foo()<CR>
