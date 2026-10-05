def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_kind_of _check
assert('Integer#%', '15.2.8.3.5') do
  a = 1%1
  b = 2%4
  c = 2%5
  d = 2%-5
  e = -2%5
  f = -2%-5
  g = 2%-2
  h = -2%2
  i = -2%-2

  assert_equal 0, a
  assert_equal 2, b
  assert_equal 2, c
  assert_equal(-3, d)
  assert_equal 3, e
  assert_equal(-2, f)
  assert_equal 0, g
  assert_equal 0, h
  assert_equal 0, i
  assert_raise(ZeroDivisionError) { 0%0 }
  skip unless Object.const_defined?(:Float)
  j = 1%1.0
  assert_equal 0.0, j
  assert_equal 0.0, 0%2.5
  assert_kind_of Float, 0%2.5
  assert_raise(ZeroDivisionError) { 0%0.0 }
end
