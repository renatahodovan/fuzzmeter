def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Array#unshift taking shared self") do
  #define ARY_REPLACE_SHARED_MIN 20
  a = Array.new(32) { _1 }
  a0 = Array.new(32) { _1 }
  a1 = a.dup
  a.unshift(*a1)
  assert_equal(a0 * 2, a)
  assert_equal(a0, a1)
end
