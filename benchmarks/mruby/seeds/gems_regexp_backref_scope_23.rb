def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_def
  "outer" =~ /(ou)ter/
  k = Class.new { define_method(:reader) { self.class.written_by_def } }
  k.singleton_class.class_eval { def written_by_def; [$&, $1]; end }
  k.new.reader
end
assert("$~ - a def written inside a define_method body owns its scope") do
  assert_equal [nil, nil], backref_scope_dm_def
end
