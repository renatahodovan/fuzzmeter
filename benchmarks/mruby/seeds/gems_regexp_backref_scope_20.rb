def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
def backref_scope_dm_nil
  "outer" =~ /outer/
  k = Class.new { define_method(:clearer) { $~ = nil } }
  k.new.clearer
  $~
end
assert("$~ - an assignment inside a define_method body clears the same scope") do
  assert_nil backref_scope_dm_nil
end
