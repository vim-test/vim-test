if !exists('g:test#go#gotest#file_pattern')
  let g:test#go#gotest#file_pattern = '\v[^_].*_test\.go$'
endif

function! test#go#gotest#test_file(file) abort
  return test#go#test_file('gotest', g:test#go#gotest#file_pattern, a:file)
endfunction

function! test#go#gotest#build_position(type, position) abort
  let l:gotest_args = ''
  if exists('g:test#go#gotest#args')
    let l:gotest_args = '-args ' . g:test#go#gotest#args
  endif

  if a:type ==# 'suite'
    return ['./...', l:gotest_args]
  else
    let path = './'.fnamemodify(a:position['file'], ':h')

    if a:type ==# 'file'
      return path ==# './.' ? [] : [path . '/...']
    elseif a:type ==# 'nearest'
      let name = test#base#nearest_test(a:position, g:test#go#patterns)
      if test#go#is_testify() == 1
        let suite_name = test#go#nearest_suite_name(a:position)
        if !empty(suite_name)
          let suite_testcase_name = test#go#get_suite_testcase_name(suite_name)
          let nearest = s:nearest_test(name)
          return empty(nearest) ? [] : [path, '-run '.shellescape(suite_testcase_name.'$') . ' -testify.m ' .shellescape(nearest, 1)]
        endif
      endif
      let nearest = s:nearest_test(name)
      let table_name = s:table_subtest(name)
      if empty(nearest)
        let command = []
      elseif !empty(table_name)
        let command = ['-run '.shellescape(table_name, 1), path]
      else
        let command = ['-run '.shellescape(nearest.'$', 1), path]
      endif
      return add(command, l:gotest_args)
    endif
  endif
endfunction

" Target names from Go's internal/syslist KnownOS and KnownArch, plus unix.
let s:platform_tags = [
      \ 'aix', 'android', 'darwin', 'dragonfly', 'freebsd', 'hurd', 'illumos',
      \ 'ios', 'js', 'linux', 'nacl', 'netbsd', 'openbsd', 'plan9', 'solaris',
      \ 'wasip1', 'windows', 'zos', 'unix',
      \ '386', 'amd64', 'amd64p32', 'arm', 'armbe', 'arm64', 'arm64be', 'loong64',
      \ 'mips', 'mipsle', 'mips64', 'mips64le', 'mips64p32', 'mips64p32le',
      \ 'ppc', 'ppc64', 'ppc64le', 'riscv', 'riscv64', 's390', 's390x',
      \ 'sparc', 'sparc64', 'wasm',
      \ ]

function! test#go#gotest#build_args(args) abort
  if index(a:args, './...') >= 0
    return a:args
  endif
  let tags = []
  let index = 1
  let pattern = '^//\s*\%(go:build\|+build\)\s\+\(.\+\)'
  while index <= getbufinfo('%')[0]['linecount']
    let line = trim(getbufline('%', l:index)[0])
    if l:line =~# '^package '
      break
    endif
    let tag = substitute(line, l:pattern, '\1', '')
    if l:tag != l:line
      for val in split(l:tag, '[[:space:],()&|]\+')
        " Forcing another platform tag can select incompatible standard-library files.
        if index(s:platform_tags, substitute(l:val, '^!', '', '')) == -1 && index(l:tags, l:val) == -1
          call add(l:tags, l:val)
        endif
      endfor
    endif
    let index += 1
  endwhile
  if len(l:tags) == 0
    return a:args
  else
    let args = ['-tags=' . join(l:tags, ',')] + a:args
    return l:args
  endif
endfunction

function! test#go#gotest#executable() abort
  return 'go test'
endfunction

function! s:nearest_test(name) abort
  let name = join(a:name['namespace'] + a:name['test'], '/')
  let without_spaces = substitute(name, '\s', '_', 'g')
  let escaped_regex = substitute(without_spaces, '\([\[\].*+?|$^()]\)', '\\\1', 'g')
  return escaped_regex
endfunction

function! s:table_subtest(name) abort
  if a:name['test_line'] > 0 && getline(a:name['test_line']) =~# '\v^\s*name:\s*"'
    return join(a:name['namespace'] + a:name['test'], '/')
  endif
endfunction
