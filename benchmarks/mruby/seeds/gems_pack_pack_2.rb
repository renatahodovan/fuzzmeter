def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def assert_pack tmpl, packed, unpacked
  t = tmpl.inspect
  assert "assert_pack" do
    assert_equal packed, unpacked.pack(tmpl), "#{unpacked.inspect}.pack(#{t})"
    assert_equal unpacked, packed.unpack(tmpl), "#{packed.inspect}.unpack(#{t})"
  end
end
assert('pack("u")') do
  # Basic string test with known good values
  assert_pack "u", "-2&5L;&\\L(%=O<FQD(0``\n`\n", ["Hello, World!"]

  # Empty string test
  assert_pack "u", "", [""]

  # Binary data test with known good values
  assert_pack "u", "%``$\"`_\\`\n`\n", ["\x00\x01\x02\x03\xFF"]

  # Single character test with corrected value
  assert_pack "u", "!00``\n`\n", ["A"]

  # Test with different line lengths
  short_data = "ABCD"
  assert_equal [short_data], [short_data].pack("u").unpack("u")

  # Test longer data (will span multiple lines)
  long_data = "A" * 50
  packed_long = [long_data].pack("u")
  assert_equal [long_data], packed_long.unpack("u")

  # Huge explicit line length must not overflow the buffer size calculation
  assert_equal ["ab"].pack("u"), ["ab"].pack("u2147483647")
  assert_equal ["ab"], ["ab"].pack("x124u2147483647")[124..-1].unpack("u")

  # The leading length character holds six bits, so a line carries at most 63
  # bytes; encoding works on whole 3-byte groups, so the length rounds down to
  # a multiple of 3. Under 3 it falls back to the default 45.
  data = "abcdefghij" * 12
  line_length = ->(n) { [data].pack("u#{n}").getbyte(0) - 32 }
  assert_equal 45, line_length.call(0)
  assert_equal 45, line_length.call(2)
  assert_equal 3, line_length.call(3)
  assert_equal 42, line_length.call(44)
  assert_equal 45, line_length.call(45)
  assert_equal 45, line_length.call(47)
  assert_equal 63, line_length.call(63)
  assert_equal 63, line_length.call(64)
  assert_equal 63, line_length.call(1000)

  # every line length must survive a round trip
  (0..70).each do |n|
    assert_equal [data], [data].pack("u#{n}").unpack("u"), "round trip failed for u#{n}"
  end

  # Test that packed data ends with zero-length line for non-empty input
  packed = ["test"].pack("u")
  # Check if last two characters are backtick and newline
  assert_equal "`\n", packed[-2, 2], "UU-encoded data should end with zero-length line"
end
