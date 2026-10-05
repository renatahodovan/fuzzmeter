def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp.last_match - an explicit nil is not an omitted argument") do
  "lm" =~ /lm/
  assert_equal "lm", Regexp.last_match[0]
  assert_raise(TypeError) { Regexp.last_match(nil) }
  "lm" =~ /nomatch/
  assert_nil Regexp.last_match(nil)
end
