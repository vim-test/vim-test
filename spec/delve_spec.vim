source spec/support/helpers.vim

describe "Delve"

  before
    let g:test#go#runner = "delve"
    cd spec/fixtures/delve
  end

  after
    call Teardown()
    cd -
  end

  it "runs nearest tests"
    view +5 normal_test.go
    TestNearest

    Expect g:test#last_command == 'dlv test ./. -- -test.run ''TestNumbers$'''

    view +9 normal_test.go
    TestNearest

    Expect g:test#last_command == 'dlv test ./. -- -test.run ''Testテスト$'''

    view +13 normal_test.go
    TestNearest

    Expect g:test#last_command == 'dlv test ./. -- -test.run ''ExampleSomething$'''

    view +15 testify_test.go
    TestNearest

    Expect g:test#last_command == 'dlv test ./. -- -test.run ''TestCalculatorTestSuite$'' -testify.m ''TestSum'''

    view +17 ginkgo_test.go
    TestNearest

    Expect g:test#last_command == "dlv test ./. -- -ginkgo.focus='should paginate the result'"
  end

  it "runs the nearest named testify subtest"
    view +14 testify_subtests_test.go
    TestNearest
    Expect g:test#last_command == 'dlv test ./. -- -test.run ''TestCalculatorSubtestSuite$'' -testify.m ''TestSum'''

    view +16 testify_subtests_test.go
    TestNearest
    Expect g:test#last_command == 'dlv test ./. -- -test.run ''^TestCalculatorSubtestSuite$/^TestSum$/^with_negative_numbers$'' -testify.m ''TestSum'''

    view +18 testify_subtests_test.go
    TestNearest
    Expect g:test#last_command == 'dlv test ./. -- -test.run ''^TestCalculatorSubtestSuite$/^TestSum$/^with_negative_numbers$/^including_zero$'' -testify.m ''TestSum'''

    view +23 testify_subtests_test.go
    TestNearest
    Expect g:test#last_command == 'dlv test ./. -- -test.run ''^TestCalculatorSubtestSuite$/^TestSum$/^with_positive_numbers$'' -testify.m ''TestSum'''

    view +27 testify_subtests_test.go
    TestNearest
    Expect g:test#last_command == 'dlv test ./. -- -test.run ''TestCalculatorSubtestSuite$'' -testify.m ''TestSum'''

    view +32 testify_subtests_test.go
    TestNearest
    Expect g:test#last_command == 'dlv test ./. -- -test.run ''TestCalculatorSubtestSuite$'' -testify.m ''TestSum'''
  end

  it "a name containing / is unselectable"
    view +36 testify_subtests_test.go
    TestNearest
    Expect g:test#last_command == 'dlv test ./. -- -test.run ''TestCalculatorSubtestSuite$'' -testify.m ''TestSum'''
  end

  it "runs nearest tests in subdirectory"
    view +5 mypackage/normal_test.go
    TestNearest

    Expect g:test#last_command == 'dlv test ./mypackage -- -test.run ''TestNumbers$'''

    view +9 mypackage/normal_test.go
    TestNearest

    Expect g:test#last_command == 'dlv test ./mypackage -- -test.run ''Testテスト$'''

    view +13 mypackage/normal_test.go
    TestNearest

    Expect g:test#last_command == 'dlv test ./mypackage -- -test.run ''ExampleSomething$'''
  end

  it "runs file test if nearest test couldn't be found"
    view +1 normal_test.go
    TestNearest

    Expect g:test#last_command == 'dlv test'
  end

  it "runs file tests"
    view normal_test.go
    TestFile

    Expect g:test#last_command == 'dlv test'
  end

  it "runs tests in subdirectory"
    view mypackage/normal_test.go
    TestFile

    Expect g:test#last_command == 'dlv test ./mypackage/...'
  end

  it "runs test suites"
    view normal_test.go
    TestSuite

    Expect g:test#last_command == 'dlv test ./...'
  end

  describe "when options are defined"
    before
      let g:test#go#delve#options = '-test.v'
    end
    after
      unlet g:test#go#delve#options
    end
    it "appends options to the end in a suite test"
      view normal_test.go
      TestSuite

      Expect g:test#last_command == 'dlv test ./... -- -test.v'
    end
    it "appends options to the end in a nearest test"
      view +5 normal_test.go
      TestNearest

      Expect g:test#last_command == 'dlv test ./. -- -test.run ''TestNumbers$'' -test.v'
    end
  end
end
