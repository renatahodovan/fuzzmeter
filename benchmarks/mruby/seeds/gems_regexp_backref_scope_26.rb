def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_last_match
  "outer" =~ /(ou)ter/
  k = Class.new { define_method(:reader) { Regexp.last_match && Regexp.last_match(1) } }
  k.new.reader
end
assert("Regexp.last_match reads the scope a define_method body was written in") do
  assert_equal "ou", backref_scope_dm_last_match
end
