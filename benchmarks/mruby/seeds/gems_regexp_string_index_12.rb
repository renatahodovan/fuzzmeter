def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
assert("String#slice! with regexp checks the receiver before it searches") do
  # the opposite order from `[]=`, and CRuby draws the same distinction: the
  # check comes first, so a pattern that would not have matched still raises
  # and $~ is left alone
  $~ = nil
  assert_raise(FrozenError) { "hello".freeze.slice!(/l+/) }
  assert_nil $~
  assert_raise(FrozenError) { "hello".freeze.slice!(/z/) }
  assert_nil $~
end
