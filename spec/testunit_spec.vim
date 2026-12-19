source spec/support/helpers.vim

describe "TestUnit"

  before
    cd spec/fixtures/testunit
  end

  after
    call Teardown()
    call delete('Gemfile')
    call delete('Rakefile')
    cd -
  end

  it "runs nearest tests"
    view +2 test/test_math.rb
    TestNearest

    Expect g:test#last_command == 'ruby test/run.rb --location=test/test_math.rb:2'
  end

  it "runs file tests"
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'ruby test/run.rb --location=test/test_math.rb'

    view test/math_test.rb
    TestFile

    Expect g:test#last_command == 'ruby test/run.rb --location=test/math_test.rb'

    view test/test-math.rb
    TestFile

    Expect g:test#last_command == 'ruby test/run.rb --location=test/test-math.rb'

    view test/math-test.rb
    TestFile

    Expect g:test#last_command == 'ruby test/run.rb --location=test/math-test.rb'
  end

  it "runs test suites"
    view test/test_math.rb
    TestSuite

    Expect g:test#last_command == 'ruby test/run.rb'
  end

  it "uses Bundler when there is a Gemfile"
    call writefile([], 'Gemfile')
    view test/test_math.rb
    TestSuite

    Expect g:test#last_command == 'bundle exec ruby test/run.rb'
  end

  it "finds test/run-test.rb and test/run_test.rb"
    for script in ['test/run-test.rb', 'test/run_test.rb']
      call rename('test/run.rb', script)
      try
        view test/test_math.rb
        TestSuite

        Expect g:test#last_command == 'ruby '.script
      finally
        call rename(script, 'test/run.rb')
      endtry
    endfor
  end

  it "prefers the script to a Rake task"
    call writefile(['Rake::TestTask.new'], 'Rakefile')
    view test/test_math.rb
    TestSuite

    Expect g:test#last_command == 'ruby test/run.rb'
  end

end

describe "TestUnit with a Rake task"

  before
    cd spec/fixtures/testunit_rake
  end

  after
    call Teardown()
    call delete('Gemfile')
    cd -
  end

  it "runs nearest tests"
    view +2 test/test_math.rb
    TestNearest

    Expect g:test#last_command == 'rake test TEST="test/test_math.rb" TESTOPTS="--location=test/test_math.rb:2"'
  end

  it "runs file tests"
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'rake test TEST="test/test_math.rb"'
  end

  it "runs test suites"
    view test/test_math.rb
    TestSuite

    Expect g:test#last_command == 'rake test'
  end

  it "escapes arguments in TESTOPTS"
    view test/test_math.rb
    " :TestSuite can't take '"': it starts a comment there
    call test#run('suite', ['--name="test_addition"'])

    Expect g:test#last_command == 'rake test TESTOPTS="--name=\"test_addition\""'
  end

  it "uses Bundler when there is a Gemfile"
    call writefile([], 'Gemfile')
    view +2 test/test_math.rb
    TestNearest

    Expect g:test#last_command == 'bundle exec rake test TEST="test/test_math.rb" TESTOPTS="--location=test/test_math.rb:2"'
  end

end

describe "TestUnit with the test-unit command"

  before
    cd spec/fixtures/testunit_command
  end

  after
    call Teardown()
    call delete('Rakefile')
    cd -
  end

  it "runs nearest tests"
    view +2 test/test_math.rb
    TestNearest

    Expect g:test#last_command == 'test-unit test/test_math.rb --location=test/test_math.rb:2'
  end

  it "runs file tests"
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'test-unit test/test_math.rb'
  end

  it "runs test suites"
    view test/test_math.rb
    TestSuite

    Expect g:test#last_command == 'test-unit test'
  end

  it "passes arguments"
    view test/test_math.rb
    TestSuite --name=test_addition

    Expect g:test#last_command == 'test-unit test --name=test_addition'
  end

  it "ignores a Rakefile without a Rake task"
    call writefile(['task :default'], 'Rakefile')
    view test/test_math.rb
    TestSuite

    Expect g:test#last_command == 'test-unit test'
  end

end

describe "TestUnit with a single file"

  before
    cd spec/fixtures/testunit_single
  end

  after
    call Teardown()
    cd -
  end

  it "runs test suites in the current directory"
    view test_math.rb
    TestSuite

    Expect g:test#last_command == 'test-unit'
  end

end

describe "TestUnit detection"

  before
    " The test file doesn't have "Test::Unit::TestCase". Only the project tells.
    cd spec/fixtures/testunit_detection
  end

  after
    call Teardown()
    call delete('.test-unit')
    call delete('test-unit.yml')
    call delete('Gemfile')
    call delete('gems.rb')
    call delete('math.gemspec')
    call delete('test/test_comment.rb')
    cd -
  end

  it "finds .test-unit"
    call writefile([], '.test-unit')
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'test-unit test/test_math.rb'
  end

  it "finds test-unit.yml"
    call writefile([], 'test-unit.yml')
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'test-unit test/test_math.rb'
  end

  it "finds the test-unit gem in Gemfile"
    call writefile(['gem "test-unit"'], 'Gemfile')
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'bundle exec test-unit test/test_math.rb'
  end

  it "finds the test-unit gem in gems.rb"
    call writefile(["gem 'test-unit'"], 'gems.rb')
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'test-unit test/test_math.rb'
  end

  it "finds the test-unit gem in a gemspec"
    call writefile(['spec.add_development_dependency("test-unit")'], 'math.gemspec')
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'test-unit test/test_math.rb'
  end

  it "finds a plugin of test-unit in Gemfile"
    call writefile(['gem "test-unit-rr"'], 'Gemfile')
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'bundle exec test-unit test/test_math.rb'
  end

  it "ignores the test-unit gem in a comment"
    call writefile(['# gem "test-unit"'], 'Gemfile')
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'bundle exec ruby -Itest test/test_math.rb'
  end

  it "ignores Test::Unit::TestCase in a comment"
    call writefile(['# class TestMath < Test::Unit::TestCase'], 'test/test_comment.rb')
    view test/test_comment.rb
    TestFile

    Expect g:test#last_command == 'ruby -Itest test/test_comment.rb'
  end

  it "leaves other projects to Minitest"
    view test/test_math.rb
    TestFile

    Expect g:test#last_command == 'ruby -Itest test/test_math.rb'
  end

  it "takes only test files"
    call writefile([], '.test-unit')

    " Other runners may take these files, so this doesn't use :TestFile
    Expect test#ruby#testunit#test_file('test/test_math.rb') to_be_true
    Expect test#ruby#testunit#test_file('test/helper.rb') to_be_false
    Expect test#ruby#testunit#test_file('test/contest_math.rb') to_be_false
    Expect test#ruby#testunit#test_file('test_helper/math.rb') to_be_false
  end

end
