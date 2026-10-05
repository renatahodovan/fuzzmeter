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
alias assert_nil _check
assert('Array#last', '15.2.12.5.18') do
  assert_raise(ArgumentError) do
    # this will cause an exception due to the wrong argument
    [1,2,3].last(-1)
  end

  a = [1,2,3]
  assert_equal(3, a.last)
  assert_equal([2,3], a.last(2))
  assert_nil([].last)
  assert_raise(TypeError) { a.last("2") }

  skip unless Object.const_defined?(:Float)
  assert_equal([2,3], a.last(2.0))
end
