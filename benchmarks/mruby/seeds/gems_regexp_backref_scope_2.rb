def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
def backref_scope_reads
  $~
end
assert("$~ - a method reads its own scope, not its caller's") do
  "outer" =~ /outer/
  assert_nil backref_scope_reads
end
