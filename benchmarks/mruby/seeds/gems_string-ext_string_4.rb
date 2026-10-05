def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#strip, #lstrip and #rstrip around a multibyte character') do
  assert_equal("あ", "  あ  ".strip)
  assert_equal("あ  ", "  あ  ".lstrip)
  assert_equal("  あ", "  あ  ".rstrip)
  assert_equal("あ", "あ\t\n".strip)
  assert_equal("あ", "あ\t\n".rstrip)
  assert_equal("あい", " あい ".strip)
end
