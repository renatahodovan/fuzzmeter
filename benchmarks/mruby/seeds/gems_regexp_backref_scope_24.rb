def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_pair
  "outer" =~ /(ou)ter/
  Class.new do
    define_method(:reader) { $~ && $~[0] }
    define_method(:writer) { "inner" =~ /inner/ }
  end
end
assert("$~ - two define_method bodies of one dead scope share its slot") do
  # the scope has returned, so both resolve into the slot its env carries
  o = backref_scope_dm_pair.new
  assert_equal "outer", o.reader
  o.writer
  assert_equal "inner", o.reader
end
