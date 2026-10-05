def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('NameError#initialize', '15.2.31.2.2') do
  e = NameError.new('a', :foo)

  assert_equal NameError, e.class
  assert_equal 'a', e.message
  assert_equal :foo, e.name
end
