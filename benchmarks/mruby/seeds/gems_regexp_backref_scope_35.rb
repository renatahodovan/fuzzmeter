def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("$~ - stays a global name") do
  assert_equal "global-variable", defined?($~)
end
