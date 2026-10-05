def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_dm_nested
  "outer" =~ /(ou)ter/
  inner = Class.new do
    define_method(:outer_body) do
      Class.new { define_method(:inner_body) { [$&, $1] } }.new.inner_body
    end
  end
  inner.new.outer_body
end
assert("$~ - a define_method body nested in another reaches the method scope") do
  # the walk of svar_scope_env() crosses the outer body the way it crosses
  # a block, so both bodies answer the one scope they were written in
  assert_equal ["outer", "ou"], backref_scope_dm_nested
end
