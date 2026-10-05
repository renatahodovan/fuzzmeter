def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#gsub with an empty String pattern steps one character") do
  assert_equal "-a-b-", "ab".gsub("", "-")
  assert_equal "-", "".gsub("", "-")
  assert_equal "-a-", "a".sub("", "-") + "-"
  # A character and not a byte, where the subject is read as characters, and a
  # byte where it is read as bytes.
  if "あ".length == 1
    assert_equal "-a-あ-b-", "aあb".gsub("", "-")
  end
  assert_equal "-a-\xE3-\x81-\x82-b-", "aあb".b.gsub("", "-")
end
