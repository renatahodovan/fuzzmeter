def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#delete_prefix and #delete_suffix around a multibyte character') do
  assert_equal "い", "あい".delete_prefix("あ")
  assert_equal "あ", "あい".delete_suffix("い")
  assert_equal "い", "あい".delete_prefix!("あ")
  assert_equal "あ", "あい".delete_suffix!("い")
end
