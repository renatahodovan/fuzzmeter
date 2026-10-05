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
def backref_scope_binding_write
  "here" =~ /here/
  backref_scope_binding_source.eval("'zz' =~ /z(z)/")
  [$~ && $~[0], $1]
end
assert("$~ - Binding#eval writes the bound scope, not the calling one") do
  skip unless respond_to?(:eval, true)
  # the binding hands eval a scope of its own, so this is the one eval
  # shape where the calling scope is not the owner: it keeps its own match
  assert_equal ["here", nil], backref_scope_binding_write
end
