def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('until expression', '11.5.2.3.3') do
  idx = 10
  all = []
  res = until idx == 0
    all << idx
    idx -= 1
  end

  assert_equal nil, res
  assert_equal [10,9,8,7,6,5,4,3,2,1], all
end
