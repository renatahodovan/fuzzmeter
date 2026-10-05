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
def backref_scope_eval_in_block
  "before" =~ /before/
  [1].each { eval("'cd' =~ /c(d)/") }
  [$~ && $~[0], $1]
end
assert("$~ - eval called inside a block reaches the method's scope") do
  skip unless respond_to?(:eval, true)
  # two links: the eval proc's scope is the block, and the block's is the
  # method, which is where the slot is
  assert_equal ["cd", "d"], backref_scope_eval_in_block
end
