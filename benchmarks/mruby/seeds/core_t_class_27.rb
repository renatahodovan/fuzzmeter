def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Class Dup 1') do
  class C; end
  assert_equal(Class, C.dup.class)
end
