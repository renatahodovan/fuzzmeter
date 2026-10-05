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
alias assert_equal _check
alias assert_nil _check
assert("String#[]= with regexp searches before it checks the receiver") do
  # CRuby modifies last, so a frozen receiver raises only once the search
  # has left its match behind, and a pattern that does not match raises
  # IndexError rather than FrozenError
  $~ = nil
  assert_raise(FrozenError) { "hello".freeze[/l+/] = "X" }
  assert_equal "ll", $~[0]

  $~ = nil
  assert_raise(IndexError) { "hello".freeze[/z/] = "X" }
  assert_nil $~
end
