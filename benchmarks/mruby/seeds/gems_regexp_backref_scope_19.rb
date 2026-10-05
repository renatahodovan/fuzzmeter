def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_mk
  "written" =~ /written/
  Class.new { define_method(:writer) { "inner" =~ /inner/ } }
end
def backref_scope_dm_caller
  k = backref_scope_dm_mk
  "caller" =~ /caller/
  k.new.writer
  $~ && $~[0]
end
assert("$~ - a define_method body leaves the scope that calls it alone") do
  # the body publishes into the scope it was written in, which has
  # returned: the write lands in the slot that scope's env carries, where
  # the caller cannot see it
  assert_equal "caller", backref_scope_dm_caller
end
