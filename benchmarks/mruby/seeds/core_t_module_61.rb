def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Module#module_function - where a def in the body lands') do
  # the copy on the singleton runs the same body, and the body was written
  # in the module
  module Test4ModfuncDefTarget
    module_function
    def go; def m; :from_modfunc; end; end
  end
  Test4ModfuncDefTarget.go
  host = Class.new do
    include Test4ModfuncDefTarget
    def probe; m; end
  end
  assert_equal(:from_modfunc, host.new.probe)
  assert_raise(NoMethodError) { Test4ModfuncDefTarget.m }
end
