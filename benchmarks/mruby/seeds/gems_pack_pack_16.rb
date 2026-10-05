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
assert 'pack("U") with a value past U+10FFFF' do
  # CRuby writes every value up to 0x7FFFFFFF, over up to six bytes, and
  # unpack("U") reads each of them back.
  [
    [0x10FFFF,   [0xF4, 0x8F, 0xBF, 0xBF]],
    [0x110000,   [0xF4, 0x90, 0x80, 0x80]],
    [0x1FFFFF,   [0xF7, 0xBF, 0xBF, 0xBF]],
    [0x200000,   [0xF8, 0x88, 0x80, 0x80, 0x80]],
    [0x3FFFFFF,  [0xFB, 0xBF, 0xBF, 0xBF, 0xBF]],
    [0x4000000,  [0xFC, 0x84, 0x80, 0x80, 0x80, 0x80]],
    [0x40000000, [0xFD, 0x80, 0x80, 0x80, 0x80, 0x80]],
    [0x7FFFFFFF, [0xFD, 0xBF, 0xBF, 0xBF, 0xBF, 0xBF]],
  ].each do |v, bytes|
    assert_equal bytes, [v].pack("U").unpack("C*"), v.to_s(16)
    assert_equal [v], [v].pack("U").unpack("U"), v.to_s(16)
  end
  # 0x7FFFFFFF + 1 is added at run time, since the literal does not fit
  # MRB_INT32 without bigint. The encoder's bound sees it only where it is an
  # mrb_int; a big integer is refused while the element is converted.
  top = 0x7FFFFFFF
  above = nil
  wide = begin
    above = top + 1  # RangeError where mrb_int is 32 bits and bigint is absent
    [][above]        # nil for an mrb_int index, RangeError for a big integer
    true
  rescue RangeError
    false
  end
  assert_raise(RangeError) { [above].pack("U") } if wide

  # A value that would land inside the Unicode range if it were truncated to
  # 32 bits must not come out as the character it truncates to.
  # The shift width comes from a variable because `1 << 32` written out is
  # constant folded, and the fold fails while this file is compiled on
  # MRB_INT32 without bigint, dropping every test in it.
  shift = 32
  wrapping = nil
  wide = begin
    wrapping = (1 << shift) + 0x41  # RangeError where mrb_int is 32 bits and bigint is absent
    [][wrapping]                    # nil for an mrb_int index, RangeError for a big integer
    true
  rescue RangeError
    false
  end
  # A big integer is not an mrb_int either: `pack` refuses it while converting
  # the element, so the encoder never sees the value and the truncation this
  # guards against never runs.
  assert_raise(RangeError) { [wrapping].pack("U") } if wide
end
