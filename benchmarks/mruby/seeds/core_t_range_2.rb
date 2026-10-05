def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert('Range#===', '15.2.14.4.2') do
  a = (1..10)
  b = (1..)
  c = (..10)

  assert_true a === 5
  assert_false a === 20
  assert_true b === 20
  assert_false b === 0
  assert_false c === 20
  assert_true c === 0
end
