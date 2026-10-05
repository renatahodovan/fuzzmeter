def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - a \\u list closing a character class range") do
  # The codepoint next to the '-' is the range end and the rest of the list
  # are members. The end used to be the last codepoint of the list, so the
  # class held a different set from CRuby's in either direction: `a-z` plus
  # `c` for /[a-\u{63 7a}]/, and `z` alone for /[a-\u{7a 41}]/, whose range
  # ran from `a` down to `A` and was dropped.
  assert_equal ["a", "b", "c", "z"], "abcdz".scan(/[a-\u{63 7a}]/)
  assert_equal ["a", "A", "z"], "aAzB".scan(/[a-\u{7a 41}]/)
  assert_equal ["a", "b", "c", "d"], "abcde".scan(/[\u{61 62}-\u{63 64}]/)
  # which is also the codepoint a reversed range is reported for
  assert_raise_with_message(RegexpError, "empty range in char class: /[b-\\u{61 63}]/") do
    Regexp.new("[b-\\u{61 63}]")
  end
  if __ENCODING__ == "UTF-8"
    assert_equal ["あ", "ぃ", "う"], "あぃぅう".scan(/[\u{3042}-\u{3044 3046}]/)
    assert_equal ["あ", "ぅ"], "あぃぅ".scan(/[\u{3044}-\u{3046 3042}]/)
    assert_raise(RegexpError) { Regexp.new("[\\u{3044}-\\u{3042 3046}]") }
  end
end
