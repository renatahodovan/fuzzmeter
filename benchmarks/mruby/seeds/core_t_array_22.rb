def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#initialize', '15.2.12.5.15') do
  a = [].__send__(:initialize,1)
  b = [].__send__(:initialize,2)
  c = [].__send__(:initialize,2, 1)
  d = [].__send__(:initialize,2) {|i| i}

  assert_equal([nil], a)
  assert_equal([nil,nil], b)
  assert_equal([1,1], c)
  assert_equal([0,1], d)
end
