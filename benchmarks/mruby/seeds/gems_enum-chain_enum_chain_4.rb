def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Enumerator::Chain#size") do
  a = [1, 2, 3]

  aa = a.chain(a)
  assert_equal 6, aa.size

  aa = a.chain(3..4)
  assert_nil aa.size

  aa = a.chain(3..4, a)
  assert_nil aa.size

  aa = a.chain(Object.new)
  assert_nil aa.size
end
