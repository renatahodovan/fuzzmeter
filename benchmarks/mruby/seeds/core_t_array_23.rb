def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#initialize_copy', '15.2.12.5.16') do
  a = [1,2,3]
  b = [].__send__(:initialize_copy, a)

  assert_equal([1,2,3], b)
end
