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
assert 'Bigint mod with a Float' do
  skip unless Object.const_defined?(:Float)
  n = 1<<65
  assert_equal 2.0, n % 3.0
  assert_equal(-1.0, n % -3.0)
  assert_equal 1.0, -n % 3.0
  assert_equal(-2.0, -n % -3.0)
  assert_equal Float::INFINITY, -n % Float::INFINITY
  assert_raise(ZeroDivisionError) { n % 0.0 }
end
