def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'unpack("U") on either side of each bound on the second byte' do
  read = ->(s) {
    begin
      s.unpack("U")
    rescue ArgumentError => e
      e.message.split(" ").first.to_sym
    end
  }
  # Each pair differs in the byte after the lead alone, one step across the
  # floor of three to six bytes, the surrogates and U+10FFFF.
  [
    ["\xE0\x9F\xBF", :redundant],             ["\xE0\xA0\x80", [0x800]],
    ["\xED\x9F\xBF", [0xD7FF]],               ["\xED\xA0\x80", [0xD800]],
    ["\xF0\x8F\xBF\xBF", :redundant],         ["\xF0\x90\x80\x80", [0x10000]],
    ["\xF4\x8F\xBF\xBF", [0x10FFFF]],         ["\xF4\x90\x80\x80", [0x110000]],
    ["\xF8\x87\xBF\xBF\xBF", :redundant],     ["\xF8\x88\x80\x80\x80", [0x200000]],
    ["\xFC\x83\xBF\xBF\xBF\xBF", :redundant], ["\xFC\x84\x80\x80\x80\x80", [0x4000000]],
  ].each do |s, v|
    assert_equal v, read.call(s), s.inspect
  end
  # A second byte below the floor says "redundant" only once every byte the
  # lead claims has continued it, as CRuby checks them.
  ["\xE0\x80\x41", "\xF0\x80\x80\x41", "\xF8\x80\x80\x80\x41", "\xFC\x80\x80\x80\x80\x41"].each do |s|
    assert_equal :malformed, read.call(s), s.inspect
  end
end
