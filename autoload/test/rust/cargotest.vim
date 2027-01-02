if !exists('g:test#rust#cargotest#file_pattern')
  let g:test#rust#cargotest#file_pattern = '\v\.rs$'
endif

if !exists('g:test#rust#cargotest#test_patterns')
  let g:test#rust#cargotest#test_patterns = {
        \ 'test': ['\v(#\[%(\w+::|rs)?test)'],
        \ 'namespace': ['\vmod (tests?)']
    \ }
endif

if !exists('g:test#rust#cargotest#patterns')
  let g:test#rust#cargotest#patterns = g:test#rust#patterns
endif

if !exists('g:test#rust#cargotest#test_options')
  let g:test#rust#cargotest#test_options = {
        \ 'nearest': ['--', '--exact'],
        \ 'file': []
    \ }
endif

function! test#rust#cargotest#test_file(file) abort
  if a:file =~# g:test#rust#cargotest#file_pattern
    if exists('g:test#rust#runner')
        return g:test#rust#runner ==# 'cargotest'
    else
      return v:true
    endif
  endif
endfunction

" This function fits libs unit testing
" Need to implement integration testing and bechmarks and examples
" TODO
function! test#rust#cargotest#build_position(type, position) abort
  " If running the whole suite, don't need to do anything
  if a:type !=# 'suite'
    " Else
    " We need the test module namespace
    let l:namespace = s:test_namespace(a:position['file'])
    let l:package = l:namespace[0]
    let l:bin = l:namespace[1]
    let l:namespace = l:namespace[2]

    if l:package != v:null
      let l:package = ['--package', l:package]
    else
      let l:package = []
    endif

    if l:bin != v:null
      let l:bin = ['--bin', l:bin]
    else
      let l:bin = []
    endif

    let l:test_options = g:test#rust#cargotest#test_options
    if type(g:test#rust#cargotest#test_options) == 1 " string
      let l:test_options = [g:test#rust#cargotest#test_options]
    endif
    if a:type ==# 'nearest'
      let l:test_name = s:nearest_test(a:position)
      if type(g:test#rust#cargotest#test_options) == 4 " dict
        let l:test_options = has_key(g:test#rust#cargotest#test_options, 'nearest') ?
                              \ g:test#rust#cargotest#test_options.nearest : ['--', '--exact']
        if type(l:test_options) == 1 " string
          let l:test_options = [l:test_options]
        endif
      endif
      return l:package + l:bin + [shellescape(l:namespace.l:test_name)] + l:test_options
    elseif a:type ==# 'file'
      if type(g:test#rust#cargotest#test_options) == 4 " dict
        let l:test_options = has_key(g:test#rust#cargotest#test_options, 'file') ?
                             \ g:test#rust#cargotest#test_options.file : []
        if type(l:test_options) == 1 " string
          let l:test_options = [l:test_options]
        endif
      endif
      " FIXME Should not run submodule tests
      return l:package + l:bin + [shellescape(l:namespace)] + l:test_options
    endif
  endif

  return []
endfunction

function! test#rust#cargotest#build_args(args) abort
  return a:args
endfunction

function! test#rust#cargotest#executable() abort
  return 'cargo test'
endfunction

function! s:nearest_test(position) abort
  " Search backward for the first test pattern (usually '#[test]')
  let name = test#base#nearest_test(a:position, g:test#rust#cargotest#test_patterns)

  " If we didn't find the '#[test]' attribute, return empty
  if empty(name['test']) || name['test'][0] !~# '#\[.*'
    return ''
  endif

  " Else
  " Search forward for the first declared method
  let name_f = test#base#nearest_test_in_lines(
    \ a:position['file'],
    \ name['test_line'],
    \ a:position['line'],
    \ g:test#rust#patterns
  \ )

  let l:module_path = test#rust#module_path_at_line(a:position['file'], name['test_line'])
  if !empty(l:module_path)
    return l:module_path . '::' . name_f['test'][0]
  else
    return name_f['test'][0]
  endif
endfunction

function! s:test_namespace(filename) abort
  let l:path = fnamemodify(a:filename, ':r')
  let l:modules = split(l:path, '/')

  " 'src/main.rs', 'src/lib.rs' and 'src/some/mod.rs' do not end
  " with actual module names
  if l:modules[-1] =~# '\v^(main|lib|mod)$'
    let l:modules = l:modules[:-2]
  endif

  let l:package = v:null
  " Find package by searching upwards for Cargo.toml
  for idx in range(len(l:modules) - 2, 0, -1)
      let l:cargo_toml = join(l:modules[:idx] + ['Cargo.toml'], '/')
      if !empty(glob(cargo_toml))
          let l:package = l:modules[idx]
          let l:modules = l:modules[idx+1:]
          " use package name, if present; only a manifest with a
          " [package] section is a package (a virtual workspace
          " manifest is not)
          let l:section = ''
          let l:has_package = v:false
          for line in readfile(l:cargo_toml)
            if line =~# '\[.\+\]' | let l:section = line | endif
            if l:section ==# '[package]'
              let l:has_package = v:true
              if line =~# 'name'
                let l:package = matchstr(line, '"\zs[^"]*\ze"')

                break
              endif
            endif
          endfor
          if !l:has_package
            let l:package = v:null
          endif

          break
      endif
  endfor

  let l:bin = v:null

  " Interpret what remains relative to the package root found above,
  " or to cwd when no manifest was found between cwd and the file.
  " 'src' is not a module
  if get(l:modules, 0, '') ==# 'src'
    call remove(l:modules, 0)
  endif

  " 'bin' is a special dir for executables, not a module
  if get(l:modules, 0, '') ==# 'bin'
    call remove(l:modules, 0)
    let l:bin = remove(l:modules, 0)
  endif

  " Build up tests module namespace
  if len(l:modules) ==# 2 && l:modules[0] ==# 'tests'
    return [l:package, l:bin, '']
  elseif len(l:modules) > 0
    return [l:package, l:bin, join(l:modules, '::') . '::']
  else
    return [l:package, l:bin, '']
  endif
endfunction
