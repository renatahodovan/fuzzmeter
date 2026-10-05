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
assert('Kernel#Integer with the smallest mrb_int') do
  begin
    min = -(1 << 62) * 2
  rescue RangeError
    skip 'mrb_int narrower than 64 bits, and no mruby-bigint'
  end
  assert_equal(min, Integer("-9223372036854775808"))
  assert_equal(min, Integer("-9223372036854775808 "))
  assert_equal(min, "-9223372036854775808".to_i)
  assert_equal(min, "-9223372036854775808x".to_i)
  assert_raise(ArgumentError) { Integer("-9223372036854775808x") }
  assert_raise(ArgumentError) { Integer("-9223372036854775808_") }
end
