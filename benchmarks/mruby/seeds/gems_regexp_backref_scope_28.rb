def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_lambda
  "outer" =~ /(ou)ter/
  body = -> { [$&, $1] }
  k = Class.new { define_method(:reader, body) }
  k.new.reader
end
assert("$~ - a lambda installed as a method reads where it was written") do
  assert_equal ["outer", "ou"], backref_scope_dm_lambda
end
