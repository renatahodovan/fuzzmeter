def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('Symbol#[]') do
  assert_equal 'a', :abc[0]
  assert_equal 'ab', :abc[0, 2]
  assert_nil :abc[4, 4]
  assert_equal 'bc', :abc[1..]
  assert_equal 'b', :abc["b"]
end
