if !exists('g:test#go#delve#file_pattern')
  let g:test#go#delve#file_pattern = g:test#go#gotest#file_pattern
endif

let s:testify_method_pattern = '\v^\s*func\s*\(\s*(\k+)\s+\*?\k+\s*\)\s+(Test\k*)\s*\('

function! test#go#delve#test_file(file) abort
  return test#go#test_file('delve', g:test#go#delve#file_pattern, a:file)
endfunction

function! test#go#delve#build_position(type, position) abort
  if a:type ==# 'suite'
    return ['./...']
  else
    let path = './'.fnamemodify(a:position['file'], ':h')

    if a:type ==# 'file'
      return path ==# './.' ? [] : [path . '/...']
    elseif a:type ==# 'nearest'
      let name = s:nearest_test(a:position)

      let contains_ginkgo_import = (search('github.com/onsi/ginkgo', 'n') > 0)

      if contains_ginkgo_import
        return empty(name) ? [] : [path, '--', '-ginkgo.focus='.shellescape(name, 1)]
      endif

      if test#go#is_testify() == 1
        let suite_name = test#go#nearest_suite_name(a:position)
        if !empty(suite_name)
          let suite_testcase_name = test#go#get_suite_testcase_name(suite_name)
          let names = s:nearest_testify(a:position)
          let name = get(names, 0, name)
          let test_filter = suite_testcase_name.'$'
          if len(names) > 1 && !empty(suite_testcase_name)
            let segments = split(join([suite_testcase_name] + names, '/'), '/', 1)
            let test_filter = join(map(segments, '"^".s:escape_test_name(v:val)."$"'), '/')
          endif
          return empty(name) ? [] : [path, '--', '-test.run '.shellescape(test_filter, 1) . ' -testify.m ' .shellescape(name, 1)]
        endif
      endif

      return empty(name) ? [] : [path, '--', '-test.run '.shellescape(name.'$', 1)]
    endif
  endif
endfunction

function! test#go#delve#build_options(args, options) abort
  let args = a:args
  if len(a:options) > 0 && index(args, '--') == -1
    let args = args + ['--']
  endif
  return args + a:options
endfunction

function! test#go#delve#build_args(args) abort
  let args = a:args

  " Optionally, if the vim-delve plugin is installed this will also include
  " any breakpoints, tracepoints, etc that have been marked in vim into the
  " state of delve when it runs.
  if exists('*delve#getInitInstructions')
    let delve_init_instructions = delve#getInitInstructions()
    if len(delve_init_instructions) > 0
      let temp_file = tempname()
      call writefile(delve_init_instructions, temp_file)
      let args = ['--init='.temp_file] + a:args
    endif
  endif

  return args
endfunction

function! test#go#delve#executable() abort
  return 'dlv test'
endfunction

function! s:nearest_testify(position) abort
  let method_patterns = {'test': [s:testify_method_pattern], 'namespace': [], 'whole_match': 1}
  let method = test#base#nearest_test(a:position, method_patterns)
  if empty(method['test'])
    return []
  endif

  let [receiver, name] = matchlist(method['test'][0], s:testify_method_pattern)[1:2]
  let run_prefix = '\v^\s*'.receiver.'\.Run\(\s*'
  let subtest_pattern = run_prefix.'.*'
  let subtest_patterns = {'test': [subtest_pattern], 'namespace': [subtest_pattern], 'whole_match': 1}
  let subtest = test#base#nearest_test_in_lines(a:position['file'], a:position['line'], method['test_line'], subtest_patterns)

  let names = [name]
  for call in subtest['namespace'] + subtest['test']
    let literal = matchlist(call, run_prefix.'"([^"\\]+)"\s*,')
    if empty(literal) || literal[1] =~ '/'
      return [name]
    endif
    call add(names, literal[1])
  endfor
  return names
endfunction

function! s:nearest_test(position) abort
  let contains_ginkgo_import = (search('github.com/onsi/ginkgo', 'n') > 0)

  if contains_ginkgo_import
    let name = test#base#nearest_test(a:position, g:test#go#ginkgo#patterns)
    return join(name['test'])
  endif

  let name = test#base#nearest_test(a:position, g:test#go#patterns)
  return s:escape_test_name(join(name['namespace'] + name['test'], '/'))
endfunction

function! s:escape_test_name(name) abort
  let without_spaces = substitute(a:name, '\s', '_', 'g')
  return substitute(without_spaces, '\([\[\].*+?|$^()]\)', '\\\1', 'g')
endfunction
