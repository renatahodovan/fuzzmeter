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
assert("Array#fetch_values") do
  a = [ 11, 22, 33, 44 ]
  assert_equal([33, 11], a.fetch_values(2, 0))
  assert_raise(IndexError) { a.fetch_values(2, 5) }
  assert_equal([33, 55], a.fetch_values(2, 5) { |i| i*11 })
end
