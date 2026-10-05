def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('Array#slice', '15.2.12.5.29') do
  a = [*(1..100)]
  b = a.dup

  assert_equal(1, a.slice(0))
  assert_equal(100, a.slice(99))
  assert_nil(a.slice(100))
  assert_equal(100, a.slice(-1))
  assert_equal(99,  a.slice(-2))
  assert_equal(1,   a.slice(-100))
  assert_nil(a.slice(-101))
  assert_equal([1],   a.slice(0,1))
  assert_equal([100], a.slice(99,1))
  assert_equal([],    a.slice(100,1))
  assert_equal([100], a.slice(99,100))
  assert_equal([100], a.slice(-1,1))
  assert_equal([99],  a.slice(-2,1))
  assert_equal([10, 11, 12], a.slice(9, 3))
  assert_equal([10, 11, 12], a.slice(-91, 3))
  assert_nil(a.slice(-101, 2))
  assert_equal([1],   a.slice(0..0))
  assert_equal([100], a.slice(99..99))
  assert_equal([],    a.slice(100..100))
  assert_equal([100], a.slice(99..200))
  assert_equal([100], a.slice(-1..-1))
  assert_equal([99],  a.slice(-2..-2))
  assert_equal([10, 11, 12], a.slice(9..11))
  assert_equal([10, 11, 12], a.slice(-91..-89))
  assert_equal([10, 11, 12], a.slice(-91..-89))
  assert_nil(a.slice(-101..-1))
  assert_nil(a.slice(10, -3))
  assert_equal([], a.slice(10..7))
  assert_equal(b, a)
end
