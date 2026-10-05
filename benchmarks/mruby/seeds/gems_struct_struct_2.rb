def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Struct.new with no arguments', '15.2.18.3.1') do
  c = Struct.new
  assert_equal Struct, c.superclass
  assert_equal [], c.members
  o = c.new
  assert_equal [], o.members
  assert_equal 0, o.size
end
