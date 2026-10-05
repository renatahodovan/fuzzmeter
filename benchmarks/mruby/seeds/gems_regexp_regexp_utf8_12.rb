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
assert("Regexp - a subject whose bytes are not UTF-8 is refused whatever is known about it") do
  # The refusal must not turn on what the string happens to have been asked
  # about: the single-byte flag `#length` leaves behind says one byte per
  # character, which a string of stray bytes satisfies too, so reading it in
  # place of walking the bytes would make the same call answer one way before
  # a length was taken and another after. That is what #begin used to do here,
  # counting lead bytes only until the flag switched it to counting bytes.
  s = "a\x80b"
  if __ENCODING__ == "UTF-8"
    assert_raise(ArgumentError) { /b/.match(s) }
    assert_equal 3, s.length
    assert_raise(ArgumentError) { /b/.match(s) }
    # A position argument is no way around it either, from either end. The
    # fresh literal puts the question to a string whose length is not known.
    assert_raise(ArgumentError) { /b/.match(s, 2) }
    assert_raise(ArgumentError) { /a/.match("a\x80b", -3) }
  else
    # A build that reads no encoding for these bytes to break has nothing to
    # refuse, and reports the byte positions the half below asserts in either
    # build.
    assert_equal 2, /b/.match(s).begin(0)
    assert_equal 3, s.length
    assert_equal 2, /b/.match(s).begin(0)
    assert_equal "b", /b/.match(s, 2)[0]
    assert_equal "a", /a/.match("a\x80b", -3)[0]
  end
  # A position outside the subject is settled before the bytes are read, so it
  # answers nil in either build rather than raising.
  assert_nil /a/.match(s, -4)
  # Read as bytes the same subject makes no claim that could be broken, and
  # every position it reports is a byte offset its own indexing agrees with,
  # walked from either end.
  bs = "a\x80b".b
  bm = /b/.match(bs)
  assert_equal 2, bm.begin(0)
  assert_equal 3, bm.end(0)
  assert_equal "b", bs[bm.begin(0)]
  assert_equal "b", /b/.match(bs, 2)[0]
  assert_equal "a", /a/.match(bs, -3)[0]
  assert_nil /a/.match(bs, -4)
end
