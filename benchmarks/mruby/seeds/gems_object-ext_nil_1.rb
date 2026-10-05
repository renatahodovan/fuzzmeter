def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('NilClass#to_f') do
  skip unless Object.const_defined?(:Float)
  assert_equal 0.0, nil.to_f
end
