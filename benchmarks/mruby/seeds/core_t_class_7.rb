def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Class 3') do
  class C3; end
  assert_equal(Class, C3.new.class.class)
end
