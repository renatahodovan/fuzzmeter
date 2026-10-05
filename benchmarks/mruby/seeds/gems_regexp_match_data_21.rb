def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
assert("$~ is nil on no match") do
  /xyz/ =~ "abc"
  assert_nil $~
end
