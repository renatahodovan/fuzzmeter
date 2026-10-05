def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#byteindex and String#byterindex with regexp") do
  assert_equal 1, "hello".byteindex(/e/)
  assert_nil "hello".byteindex(/z/)
  assert_equal 3, "hello".byteindex(/l/, 3)
  assert_equal 3, "hello".byteindex(/l/, -2)
  assert_nil "hello".byteindex(/l/, 6)
  assert_nil "hello".byteindex(/l/, -10)

  assert_equal 3, "hello".byterindex(/l/)
  assert_nil "hello".byterindex(/z/)
  assert_equal 1, "aaa".byterindex(/aa/)
  assert_equal 2, "hello".byterindex(/l/, 2)
  assert_equal 3, "hello".byterindex(/l/, 10)
  assert_nil "hello".byterindex(/l/, -10)

  # the same two searches read in the other space.  They part company with
  # `index` and `rindex` only on a build with MRB_UTF8_STRING, where the
  # answer and the position argument are both byte offsets
  if __ENCODING__ == "UTF-8"
    assert_equal 1, "あいうあいう".index(/い/)
    assert_equal 3, "あいうあいう".byteindex(/い/)
    assert_equal 4, "あいうあいう".rindex(/い/)
    assert_equal 12, "あいうあいう".byterindex(/い/)
    assert_equal 12, "あいうあいう".byteindex(/い/, 6)
    assert_equal 3, "あいうあいう".byterindex(/い/, 6)
  end
end
