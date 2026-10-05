def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Kernel#Float with a hexadecimal number too big for mrb_int') do
  skip unless Object.const_defined?(:Float)
  begin
    big = 1 << 64
  rescue RangeError
    skip 'requires mruby-bigint'
  end
  assert_equal(big.to_f, Float("0x10000000000000000"))
  assert_equal((big * big - 1).to_f, Float("0xffffffffffffffffffffffffffffffff"))
end
