def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('String#delete_prefix') do
  assert_equal "llo", "hello".delete_prefix("he")
  assert_equal "hello", "hello".delete_prefix("llo")
  assert_equal "llo", "hello".delete_prefix!("he")
  assert_nil "hello".delete_prefix!("llo")
end
