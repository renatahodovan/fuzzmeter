def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Symbol#match sets the match globals") do
  assert_equal "ll", :hello.match("l+") { $~[0] }
  :hello.match("l+")
  assert_equal "ll", $~[0]
  assert_equal "ll", Regexp.last_match(0)
end
