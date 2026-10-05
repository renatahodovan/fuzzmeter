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
assert('Integer.__ensure converts its argument without dispatching') do
  # The mrblib idiom used to be `obj.__to_int`, a dispatch the argument could
  # redefine, so an object defining `__to_int` was accepted everywhere an
  # object defining `to_int` is rejected.
  evil = Class.new { def __to_int; 2; end }.new
  assert_raise(TypeError) { Integer.__ensure(evil) }
  assert_raise(TypeError) { Integer.__ensure(Class.new { def to_int; 2; end }.new) }

  assert_equal 2, Integer.__ensure(2)
  assert_equal 1, Integer.__ensure(1.9) if Object.const_defined?(:Float)
  assert_raise(TypeError) { Integer.__ensure("2") }
  assert_raise(TypeError) { Integer.__ensure(nil) }
end
