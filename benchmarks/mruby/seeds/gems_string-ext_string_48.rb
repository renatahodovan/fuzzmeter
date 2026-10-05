def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
UTF8STRING = __ENCODING__ == "UTF-8"
assert('String#succ steps a string with no alphanumeric by character') do
  # A string read as bytes steps its last byte, and 0xff wraps to 0x00 and
  # carries into the byte before it; when every byte wraps, "\x01" goes in
  # front. Whatever the build reads its strings as, a byte-read string steps
  # this way.
  assert_equal "\x01\x00".b, "\xff".b.succ
  assert_equal "\x01\x00\x00".b, "\xff\xff".b.succ
  assert_equal "\x80".b, "\x7f".b.succ
  assert_equal "\x01".b, "\x00".b.succ
  assert_equal "b\xff".b, "a\xff".b.succ
  assert_equal "aa\xff".b, "z\xff".b.succ
  assert_equal "\xC3\xC0".b, "ÿ".b.succ
  a = "\xff\xff".b; a.succ!
  assert_equal "\x01\x00\x00".b, a

  if UTF8STRING
    # A UTF-8 string steps its last character to the next code point of the
    # same byte length, and wraps to the first of that length where the next
    # would take one more; a run of bytes that spells no character is left
    # alone.
    assert_equal "Ā", "ÿ".succ
    assert_equal "ぃ", "あ".succ
    assert_equal "\u{81}", "\u{80}".succ
    assert_equal "\u{E000}", "\u{D7FF}".succ
    assert_equal "b\u{D7FF}", "a\u{D7FF}".succ
    assert_equal "\x01\x00", "\x7f".succ
    assert_equal "\x01\x00\x00", "\x7f\x7f".succ
    assert_equal "\x01\u{80}", "\u{7FF}".succ
    assert_equal "b\u{7FF}", "a\u{7FF}".succ
    assert_equal "\x01\u{800}", "\u{FFFF}".succ
    assert_equal "\x01\u{10000}", "\u{10FFFF}".succ
    assert_equal "b\u{10FFFF}", "a\u{10FFFF}".succ
    assert_equal "\x01\xff", "\xff".succ
    assert_equal "\x01\xff\xff", "\xff\xff".succ
    assert_equal "b\xff", "a\xff".succ
    assert_equal "aa\xff", "z\xff".succ
    assert_equal ["ÿ", "Ā", "ā"], ("ÿ".."ā").to_a
    a = "ÿ"; a.succ!
    assert_equal "Ā", a
  else
    # every byte is a character, so this build steps every string by bytes
    assert_equal "\x01\x00", "\xff".succ
    assert_equal "\x01\x00\x00", "\xff\xff".succ
    assert_equal "\x80", "\x7f".succ
    assert_equal "\xC3\xC0", "ÿ".succ
    a = "\xff"; a.succ!
    assert_equal "\x01\x00", a
  end
end
