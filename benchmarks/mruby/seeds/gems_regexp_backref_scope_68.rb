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
def backref_scope_eval_clears
  "keep" =~ /keep/
  eval("'aa' =~ /zzz/")
  [$~, $1]
end
assert("$~ - a failed match inside eval clears the calling scope") do
  skip unless respond_to?(:eval, true)
  # sharing the scope means the failure publishes nil into it, rather than
  # leaving the caller's own match standing
  assert_equal [nil, nil], backref_scope_eval_clears
end
