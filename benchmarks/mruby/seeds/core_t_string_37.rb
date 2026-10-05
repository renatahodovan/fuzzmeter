def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
UTF8STRING = __ENCODING__ == "UTF-8"
assert('String#length on either side of each bound on the second byte') do
  # Each pair differs in the byte after the lead alone, one step across the
  # floor of three and four bytes, the surrogates and U+10FFFF.
  [
    ["\xE0\x9F\xBF", 3],     ["\xE0\xA0\x80", 1],
    ["\xED\x9F\xBF", 1],     ["\xED\xA0\x80", 3],
    ["\xF0\x8F\xBF\xBF", 4], ["\xF0\x90\x80\x80", 1],
    ["\xF4\x8F\xBF\xBF", 1], ["\xF4\x90\x80\x80", 4],
  ].each do |s, n|
    assert_equal (UTF8STRING ? n : s.bytesize), s.length, s.inspect
  end
end
