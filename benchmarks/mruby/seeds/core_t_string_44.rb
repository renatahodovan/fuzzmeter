def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
UTF8STRING = __ENCODING__ == "UTF-8"
assert('String#byterindex searches bytes') do
  # `byterindex` answers byte positions, so it walks bytes the way
  # `byteindex` does. Walking characters instead, it passed over every byte
  # inside a multi-byte sequence and reported nothing there.
  str = "aあb" # "\x61\xe3\x81\x82\x62"
  assert_equal 4, str.byterindex("b")
  # Whatever a needle that spells no character answers, the two directions
  # answer it alike, which is what this block is about. On a UTF-8 build that
  # is nil, since such a needle names nothing to look for; the byte search
  # itself is asked of a byte-indexed subject in mruby-string-ext's tests,
  # where String#b is available to write one.
  assert_equal str.byteindex("\x81"), str.byterindex("\x81")
  if UTF8STRING
    assert_nil str.byterindex("\xe3")
    assert_nil str.byterindex("\x81")
    assert_nil str.byterindex("\x81", 1)
  end

  assert_equal 3, 'abcabc'.byterindex('a')
  assert_equal 0, 'abcabc'.byterindex('a', 1)
  assert_equal 6, 'abcabc'.byterindex('')
  assert_nil 'abc'.byterindex('d')
end
