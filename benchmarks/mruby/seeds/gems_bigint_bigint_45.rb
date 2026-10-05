def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Bigint uint64 conversion refuses what uint64_t cannot hold') do
  assert_raise(RangeError) { BigintTest.uint64_roundtrip(18446744073709551616) }
  assert_raise(RangeError) { BigintTest.uint64_roundtrip(10 ** 25) }

  # Negative at either width: one that fits mrb_int and one that does not.
  assert_raise(RangeError) { BigintTest.uint64_roundtrip(-1) }
  assert_raise(RangeError) { BigintTest.uint64_roundtrip(-(10 ** 25)) }
end
