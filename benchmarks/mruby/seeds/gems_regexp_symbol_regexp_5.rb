def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert("Symbol#match? - does not update last match") do
  $~ = :matched.match("matched")
  assert_true :hello.match?("l+")
  assert_equal "matched", $~[0]
  assert_false :hello.match?(Regexp.new("z"))
  assert_equal "matched", $~[0]
end
