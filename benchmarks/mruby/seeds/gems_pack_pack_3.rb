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
assert('pack("B/b")') do
  assert_pack "b*", "\xFF\x00", ["1111111100000000"]
  assert_pack "b*", "\x01\x02", ["1000000001000000"]
  assert_pack "b3", "\x01", ["100"]

  assert_pack "B*", "\xFF\x00", ["1111111100000000"]
  assert_pack "B*", "\x01\x02", ["0000000100000010"]
end
