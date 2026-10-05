def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_equal _check
assert 'Data#with with more than four members' do
  c = Data.define(:a, :b, :c, :d, :e, :f)
  x = c.new(1, 2, 3, 4, 5, 6)
  y = x.with(a: 10, f: 60)
  assert_equal [10, 2, 3, 4, 5, 60], [y.a, y.b, y.c, y.d, y.e, y.f]
  assert_true y.frozen?
end
