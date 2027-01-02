source spec/support/helpers.vim

describe 'WezTerm strategy'
  before
    let g:wezterm_original_pane = $WEZTERM_PANE
    let $WEZTERM_MOCK_DIR = tempname()
    call mkdir($WEZTERM_MOCK_DIR)
    let $WEZTERM_PANE = '1'
    let g:test#wezterm#executable = fnamemodify('spec/fixtures/wezterm/wezterm', ':p')
    let g:test#wezterm#pane_id = '2'
  end

  after
    let $WEZTERM_PANE = g:wezterm_original_pane
    call delete($WEZTERM_MOCK_DIR, 'rf')
    let $WEZTERM_MOCK_DIR = ''
    unlet! g:wezterm_original_pane g:test#wezterm#executable g:test#wezterm#pane_id
  end

  it 'reuses a live cached pane'
    call writefile(['live'], $WEZTERM_MOCK_DIR . '/state')
    let cmd = "pytest -k 'a & b' \"$HOME\""
    call test#strategy#wezterm(cmd)
    Expect readfile($WEZTERM_MOCK_DIR . '/command', 'b') == [cmd . "\r"]
    Expect g:test#wezterm#pane_id == '2'
    Expect readfile($WEZTERM_MOCK_DIR . '/calls') == ['send 2']
  end

  it 'keeps the cached pane when the pane list is malformed'
    call writefile(['invalid-json'], $WEZTERM_MOCK_DIR . '/state')
    call test#strategy#wezterm('echo test')
    Expect g:test#wezterm#pane_id == '2'
    Expect readfile($WEZTERM_MOCK_DIR . '/calls') == ['send 2']
  end

  it 'reopens a closed pane from the editor without selecting a neighbor'
    call writefile(['closed'], $WEZTERM_MOCK_DIR . '/state')
    call test#strategy#wezterm('echo test')
    Expect g:test#wezterm#pane_id == '3'
    Expect readfile($WEZTERM_MOCK_DIR . '/calls') == ['split 1', 'send 3']
  end

  it 'retries a failed split without selecting a neighbor'
    call writefile(['split-error'], $WEZTERM_MOCK_DIR . '/state')
    try
      call test#strategy#wezterm('echo test')
    catch /Could not split a WezTerm pane/
    endtry
    Expect g:test#wezterm#pane_id == '2'
    Expect readfile($WEZTERM_MOCK_DIR . '/calls') == ['split 1']

    call writefile(['closed'], $WEZTERM_MOCK_DIR . '/state')
    call test#strategy#wezterm('echo test')
    Expect g:test#wezterm#pane_id == '3'
    Expect readfile($WEZTERM_MOCK_DIR . '/calls') == ['split 1', 'split 1', 'send 3']
  end
end
