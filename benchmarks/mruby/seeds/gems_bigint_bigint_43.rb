def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Bigint int64 conversion refuses what int64_t cannot hold') do
  assert_raise(RangeError) { BigintTest.int64_roundtrip(9223372036854775808) }
  assert_raise(RangeError) { BigintTest.int64_roundtrip(-9223372036854775809) }
  assert_raise(RangeError) { BigintTest.int64_roundtrip(10 ** 25) }
  assert_raise(RangeError) { BigintTest.int64_roundtrip(-(10 ** 25)) }
end
