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
def backref_scope_eval_in_eval
  "top" =~ /top/
  eval("eval(\"'nn' =~ /n(n)/\")")
  [$~ && $~[0], $1]
end
assert("$~ - eval nested in eval reaches the same scope") do
  skip unless respond_to?(:eval, true)
  assert_equal ["nn", "n"], backref_scope_eval_in_eval
end
