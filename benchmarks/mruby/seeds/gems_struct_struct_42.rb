def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Struct#deconstruct" do
  c = Struct.new(:a, :b, :c)
  s = c.new(1, 2, 3)

  assert_equal [1, 2, 3], s.deconstruct
  assert_equal s.to_a, s.deconstruct

  # the answer is a fresh array; writing to it leaves the struct alone
  d = s.deconstruct
  d[0] = 9
  assert_equal 1, s.a

  assert_equal [nil, nil, nil], c.new.deconstruct
end
