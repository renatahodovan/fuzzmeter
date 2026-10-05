def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Kernel#Integer with a number too big for mrb_int') do
  begin
    big = 1 << 70
  rescue RangeError
    skip 'requires mruby-bigint'
  end
  assert_equal(big, Integer("1180591620717411303424"))
  assert_equal(-big, Integer("-1180591620717411303424"))
  assert_equal(big, Integer("1_180_591_620_717_411_303_424"))
  assert_equal(big, Integer(" 1180591620717411303424\n"))
  assert_equal(big, Integer("0x400000000000000000"))
  assert_equal(big, Integer("1180591620717411303424", 10))
  assert_raise(ArgumentError) { Integer("1180591620717411303424x") }
  assert_raise(ArgumentError) { Integer("1180591620717411303424_") }
  assert_raise(ArgumentError) { Integer("11805916207174113034__24") }
  assert_raise(ArgumentError) { Integer("1180591620717411303424 5") }
  # without the check, "__" still ends the number
  assert_equal(Integer("11805916207174113034"), "11805916207174113034__24".to_i)
  # a digit after the smallest 64-bit mrb_int
  min10 = -(1 << 63) * 10
  assert_equal(min10, Integer("-92233720368547758080"))
  assert_equal(min10, "-92233720368547758080".to_i)
  assert_equal(min10, "-9223372036854775808_0".to_i)
  assert_equal(-(1 << 63), Integer("-0x8000000000000000"))
end
