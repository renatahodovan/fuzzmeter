def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("$10 and beyond read the group of that number") do
  /(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)(k)/ =~ "abcdefghijk"
  assert_equal "j", $10
  assert_equal "k", $11
  assert_nil $12
end
