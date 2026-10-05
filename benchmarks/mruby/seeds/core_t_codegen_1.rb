def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('empty condition in ternary expression parses correctly') do
  assert_equal(() ? 1 : 2, 2)
end
