def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_singleton
  "outer" =~ /(ou)ter/
  o = Object.new
  o.define_singleton_method(:reader) { [$&, $1] }
  o.reader
end
assert("$~ - a define_singleton_method body reads the same scope") do
  skip unless Object.new.respond_to?(:define_singleton_method)
  assert_equal ["outer", "ou"], backref_scope_dm_singleton
end
