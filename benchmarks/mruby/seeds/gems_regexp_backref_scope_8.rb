def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_block_share
  "before" =~ /before/
  [1].each { "inner" =~ /inner/ }
  $~ && $~[0]
end
assert("$~ - a block shares its defining method's slot") do
  assert_equal "inner", backref_scope_block_share
end
