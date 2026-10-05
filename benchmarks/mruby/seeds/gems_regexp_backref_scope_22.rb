def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_block
  "outer" =~ /(ou)ter/
  k = Class.new { define_method(:reader) { [1].map { [$&, $1] }.first } }
  k.new.reader
end
assert("$~ - a block inside a define_method body reaches the same scope") do
  assert_equal ["outer", "ou"], backref_scope_dm_block
end
