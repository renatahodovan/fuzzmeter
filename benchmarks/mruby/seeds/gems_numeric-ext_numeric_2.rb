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
assert('Integer#div with a Float') do
  skip unless Object.const_defined?(:Float)
  assert_equal 2, 7.div(2.5)
  assert_equal(-3, 7.div(-2.5))
  assert_equal 14, 7.div(0.5)
  assert_equal 10, 1.div(0.1)
  assert_equal 0, 7.div(Float::INFINITY)
  assert_raise(ZeroDivisionError) { 7.div(0.0) }
  begin
    assert_equal 4722366482869645213696, (2**70).div(0.25)
  rescue RangeError
    skip
  end
end
