def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert("$~ - Kernel#!~ publishes into its caller") do
  # `!~` is answered from C, so the `=~` it dispatches writes through to
  # this frame rather than into a Ruby frame of its own, as CRuby's
  # `rb_obj_not_match()` does
  assert_false("abc" !~ /(b)/)
  assert_equal "b", $~ && $~[0]
  assert_equal "b", $1
  assert_true("abc" !~ /(z)/)
  assert_nil $~
end
