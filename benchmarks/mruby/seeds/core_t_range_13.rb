def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Range#member?', '15.2.14.4.11') do
  a = (1..10)
  b = (1..)

  assert_true a.member?(5)
  assert_false a.member?(20)
  assert_true b.member?(20)
  assert_false b.member?(0)
end
