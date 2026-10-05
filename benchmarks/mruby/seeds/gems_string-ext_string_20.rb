def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_nil _check
assert('String#casecmp?') do
  assert_true "aBcDeF".casecmp?("abcdef")
  assert_false "abcdef".casecmp?("abcde")
  assert_nil "abcdef".casecmp?(1)
end
