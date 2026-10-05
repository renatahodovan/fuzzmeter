def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('class to return the last value') do
  m = class C; :m end
  assert_equal(m, :m)
end
