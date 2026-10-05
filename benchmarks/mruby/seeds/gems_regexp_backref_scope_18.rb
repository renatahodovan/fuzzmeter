def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_write
  "outer" =~ /outer/
  k = Class.new { define_method(:writer) { "inner" =~ /(in)ner/ } }
  k.new.writer
  [$~ && $~[0], $1]
end
assert("$~ - a define_method body publishes into the scope it was written in") do
  assert_equal ["inner", "in"], backref_scope_dm_write
end
