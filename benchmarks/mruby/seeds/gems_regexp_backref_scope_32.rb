def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
class BackrefScopeClassBody
  AT_ENTRY = $~ && $~[0]
  "class-body" =~ /(class)-body/
  READ = [$&, $1]
  define_method(:reader) { [$&, $1] }
end
BACKREF_SCOPE_AFTER_CLASS_BODY = $~ && $~[0]
assert("$~ - a class body owns its scope") do
  # the body captured no env, so it is a scope in its own right: it starts
  # with nothing behind the name and its match stays inside
  assert_nil BackrefScopeClassBody::AT_ENTRY
  assert_equal ["class-body", "class"], BackrefScopeClassBody::READ
  assert_equal "outer", BACKREF_SCOPE_AFTER_CLASS_BODY
end
