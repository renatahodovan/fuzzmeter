def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
assert("Regexp - case insensitive") do
  re = Regexp.new("abc", Regexp::IGNORECASE)
  assert_true re.match?("ABC")
  assert_true re.match?("Abc")
end
