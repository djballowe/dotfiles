" Send explicit yanks from Herdr scrollback to the enclosing terminal.
if $HERDR_ENV !=# '1' || !executable('base64')
  finish
endif

function! s:CopyScrollback() abort
  if v:event.operator !=# 'y' || v:event.regname !=# ''
    return
  endif
  let payload = join(systemlist('base64', getreg('"')), '')
  if !v:shell_error && !empty(payload)
    call writefile(["\e]52;c;" . payload . "\x07"], '/dev/tty', 'b')
  endif
endfunction

augroup herdr_scrollback
  autocmd!
  autocmd TextYankPost herdr-scrollback-*.txt call s:CopyScrollback()
augroup END
