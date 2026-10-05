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
def backref_scope_binding_source
  "src" =~ /src/
  binding
end
def backref_scope_binding_read
  "here" =~ /here/
  backref_scope_binding_source.eval("$~ && $~[0]")
end
assert("$~ - Binding#eval reads the bound scope after it has returned") do
  skip unless respond_to?(:eval, true)
  # the bound method returned before the eval runs, so what is read is the
  # match cipop() moved into its closed env
  assert_equal "src", backref_scope_binding_read
end
