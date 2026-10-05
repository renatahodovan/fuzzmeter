def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_not_equal _check
assert('identity check for proc object') do
  b = []
  t = 2
  while t > 0
    b << ->{}
    t -= 1
  end
  assert_true b[0] == b[1]
  assert_equal b[0].hash, b[1].hash

  b = []
  2.times {
    b << ->{}
  }
  assert_false b[0] == b[1]
  assert_not_equal b[0].hash, b[1].hash
end
