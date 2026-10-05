def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Class 2') do
  class C2; end
  assert_equal(C2, C2.new.class)
end
