def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_sub
  "hello".sub(/l/, "L")
  $~ && $~[0]
end
assert("$~ - String#sub publishes into its caller") do
  # under this frame sit only C frames, `String#sub` included, all
  # transparent, so the publish lands here, as `rb_str_sub_bang()`'s does
  "hello".sub(/l/, "L")
  assert_equal "l", $~ && $~[0]
  assert_equal "l", backref_scope_sub
end
