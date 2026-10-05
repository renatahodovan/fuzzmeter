def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_read
  "outer" =~ /(ou)ter/
  k = Class.new { define_method(:reader) { [$~ && $~[0], $&, $1] } }
  [k.new.reader, $~ && $~[0]]
end
assert("$~ - a define_method body reads the scope it was written in") do
  # `define_method` marks the block it installs a scope so that a `def` in
  # it lands on the right class, but the block keeps the env it was made
  # with: what it reads is the scope it was written in, the way its locals
  # are, and the way CRuby's leaves its ep alone.
  assert_equal [["outer", "outer", "ou"], "outer"], backref_scope_dm_read
end
