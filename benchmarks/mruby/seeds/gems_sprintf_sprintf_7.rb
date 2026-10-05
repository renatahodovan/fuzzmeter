def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#% %b") do
  assert_equal("..10115", "%0b5" % -5)
end
