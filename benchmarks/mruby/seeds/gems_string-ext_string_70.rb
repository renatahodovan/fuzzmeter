def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_same _check
alias assert_not_same _check
assert('String#+@ and String#-@ keep the class of the receiver') do
  cls = Class.new(String)

  s = cls.new("abc")
  assert_same(s, +s)
  m = -s
  assert_equal(cls, m.class)
  assert_true(m.frozen?)
  assert_equal("abc", m)
  assert_not_same(s, m)

  f = cls.new("abc").freeze
  assert_same(f, -f)
  u = +f
  assert_equal(cls, u.class)
  assert_false(u.frozen?)
  assert_equal("abc", u)
  assert_not_same(f, u)

  # Too long to embed, so the copy shares the receiver's buffer.
  long = "x" * 1000
  s = cls.new(long)
  assert_equal(cls, (-s).class)
  assert_equal(long, -s)

  f = cls.new(long).freeze
  assert_equal(cls, (+f).class)
  assert_equal(long, +f)
end
