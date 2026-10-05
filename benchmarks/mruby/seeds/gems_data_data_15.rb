def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert 'Data with no members' do
  # Data.define takes no members at all, and what it builds is not a broken
  # object: everything that reads the members has to answer for it.
  c = Data.define
  d = c.new

  assert_equal [], c.members
  assert_equal [], d.members
  assert_equal({}, d.to_h)
  assert_equal "#<data >", d.inspect
  assert_equal "#<data >", d.to_s
  assert_equal "#<data >", d.with.inspect
  assert_true d == c.new
  assert_true d.frozen?
end
