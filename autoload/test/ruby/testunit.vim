if !exists('g:test#ruby#testunit#file_pattern')
  let g:test#ruby#testunit#file_pattern = '\v((^|/)test[_-][^/]+|[_-]test)\.rb$'
endif

" test-unit and Minitest name test files in the same way. A file is of
" test-unit when it has a test case of test-unit, or when its project has a
" configuration file of test-unit or a dependency on the test-unit gem.
function! test#ruby#testunit#test_file(file) abort
  return a:file =~# g:test#ruby#testunit#file_pattern
        \ && (s:has_test_case(a:file) || s:has_configuration() || s:depends_on_test_unit())
endfunction

function! test#ruby#testunit#build_position(type, position) abort
  if a:type ==# 'nearest'
    return ['--location='.a:position['file'].':'.a:position['line']]
  elseif a:type ==# 'file'
    return ['--location='.a:position['file']]
  else
    return []
  endif
endfunction

function! test#ruby#testunit#build_args(args) abort
  let executable = test#base#executable('ruby#testunit')
  if executable =~# '\<rake\>'
    return s:build_rake_args(a:args)
  elseif executable =~# '\<test-unit$'
    return s:build_command_args(a:args)
  else
    return a:args
  endif
endfunction

" The project knows how to prepare the tests: with its script first, and then
" with its Rake task. Without them, the test-unit command runs the tests.
function! test#ruby#testunit#executable() abort
  let script = s:run_script()
  if !empty(script)
    return (test#ruby#use_bundle_exec() ? 'bundle exec ' : '').'ruby '.script
  elseif filereadable('Rakefile') && match(readfile('Rakefile'), 'Rake::TestTask') != -1
    return test#ruby#determine_executable('rake').' test'
  else
    return test#ruby#determine_executable('test-unit')
  endif
endfunction

" Rake loads only the file of TEST, and passes TESTOPTS to test-unit.
function! s:build_rake_args(args) abort
  let [files, options] = s:split_files_and_options(a:args)
  let rake_args = map(files, '"TEST=\"".v:val."\""')
  if !empty(options)
    call add(rake_args, 'TESTOPTS="'.escape(join(options), '"`').'"')
  endif
  return rake_args
endfunction

" The test-unit command loads only the given file. Without a file, it loads
" the tests in test/, or in the current directory.
function! s:build_command_args(args) abort
  let [files, options] = s:split_files_and_options(a:args)
  if empty(files) && isdirectory('test')
    return ['test'] + options
  else
    return files + options
  endif
endfunction

" --location=FILE:LINE is FILE to load, and the option to choose the test.
" --location=FILE is only FILE to load.
function! s:split_files_and_options(args) abort
  let files = []
  let options = []
  for arg in a:args
    let location = matchlist(arg, '\v^--location\=(.{-})(:\d+)?$')
    if empty(location)
      call add(options, arg)
    else
      call add(files, location[1])
      if !empty(location[2])
        call add(options, arg)
      endif
    endif
  endfor
  return [files, options]
endfunction

function! s:run_script() abort
  for script in ['test/run.rb', 'test/run-test.rb', 'test/run_test.rb']
    if filereadable(script)
      return script
    endif
  endfor
  return ''
endfunction

function! s:has_test_case(file) abort
  return filereadable(a:file) && match(readfile(a:file), '\v^[^#]*Test::Unit::TestCase') != -1
endfunction

function! s:has_configuration() abort
  return filereadable('.test-unit') || filereadable('test-unit.yml')
endfunction

" gem "test-unit" or a plugin such as gem "test-unit-rr", not in a comment
function! s:depends_on_test_unit() abort
  for file in ['Gemfile', 'gems.rb'] + glob('*.gemspec', 0, 1)
    if filereadable(file) && match(readfile(file), '\v^[^#]*["'']test-unit') != -1
      return 1
    endif
  endfor
  return 0
endfunction
