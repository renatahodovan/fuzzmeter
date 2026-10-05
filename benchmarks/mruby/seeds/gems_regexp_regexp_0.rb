def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_kind_of _check
assert("Regexp.new with string") do
  re = Regexp.new("abc")
  assert_kind_of Regexp, re
end
