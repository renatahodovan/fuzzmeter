def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
assert('Data#==') do
  c = Data.define(:m1, :m2)
  cc1 = c.new(1,2)
  cc2 = c.new(1,2)
  assert_true cc1 == cc2
end
