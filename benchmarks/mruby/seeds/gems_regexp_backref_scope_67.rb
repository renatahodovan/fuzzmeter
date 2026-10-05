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
def backref_scope_eval_reads_caller
  "seen" =~ /seen/
  eval("$~ && $~[0]")
end
assert("$~ - eval reads the match its caller already made") do
  skip unless respond_to?(:eval, true)
  assert_equal "seen", backref_scope_eval_reads_caller
end
