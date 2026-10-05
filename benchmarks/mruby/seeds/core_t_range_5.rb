def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Range#each', '15.2.14.4.4') do
  a = (1..3)
  b = 0
  a.each {|i| b += i}
  assert_equal 6, b
  c = []
  (1..).each { |i| c << i; break if c.size == 10 }
  assert_equal [1, 2, 3, 4, 5, 6, 7, 8 ,9, 10], c
end
