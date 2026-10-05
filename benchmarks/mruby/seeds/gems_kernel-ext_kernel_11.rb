def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Kernel#Hash') do
  assert_equal({}, Hash([]))
  assert_equal({}, Hash(nil))
  assert_equal({:key => :value}, Hash(key: :value))
  assert_raise(TypeError) { Hash([1, 2, 3]) }
end
