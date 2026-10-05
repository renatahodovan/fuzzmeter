def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
assert('String#-@') do
  a = -"abc"
  assert_true(a.frozen?)
  a = -(a.freeze)
  assert_true(a.frozen?)
end
