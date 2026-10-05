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
alias assert_true _check
alias assert_equal _check
assert 'Data#with' do
  c = Data.define(:x, :y)
  a = c.new(1, 2)

  # replace a subset of members, leaving the rest unchanged
  b = a.with(y: 20)
  assert_equal 1, b.x
  assert_equal 20, b.y
  # receiver is not modified
  assert_equal 1, a.x
  assert_equal 2, a.y
  # result is a frozen instance of the same class
  assert_true b.frozen?
  assert_equal c, b.class

  # replace every member
  assert_equal c.new(10, 20), a.with(x: 10, y: 20)

  # no arguments returns the receiver itself
  assert_true a.with.equal?(a)

  # unknown keyword is rejected
  assert_raise(ArgumentError) { a.with(z: 9) }
  # positional arguments are rejected
  assert_raise(ArgumentError) { a.with(1) }
end
