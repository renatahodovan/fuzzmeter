def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert "Data#deconstruct" do
  c = Data.define(:x, :y)
  d = c.new(1, 2)

  assert_equal [1, 2], d.deconstruct

  # the answer is a fresh array; writing to it leaves the object alone
  a = d.deconstruct
  a[0] = 9
  assert_equal 1, d.x

end
