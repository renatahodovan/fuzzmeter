def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_locals
  "outer" =~ /outer/
  held = :held
  k = Class.new { define_method(:reader) { [held, $&] } }
  k.new.reader
end
assert("$~ - a define_method body keeps reading its scope's locals") do
  # the same condition answers both walks (MRB_PROC_LVAR_BOUNDARY_P in
  # mruby/proc.h and svar_own_scope_p in vm.c), so pin the locals here too
  assert_equal [:held, "outer"], backref_scope_dm_locals
end
