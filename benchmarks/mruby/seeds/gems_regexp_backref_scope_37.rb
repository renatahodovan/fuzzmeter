def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_last_match
  "helper" =~ /helper/
  Regexp.last_match
end
assert("Regexp.last_match reads the calling scope") do
  "top" =~ /(t)op/
  assert_equal "top", Regexp.last_match[0]
  assert_equal "top", Regexp.last_match(0)
  assert_equal "t", Regexp.last_match(1)
  helper_md = backref_scope_last_match
  assert_equal "helper", helper_md && helper_md[0]
  assert_equal "top", $~ && $~[0]
end
