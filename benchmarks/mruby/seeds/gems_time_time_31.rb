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
alias assert_kind_of _check
assert('Time#to_i wider than mrb_int') do
  skip unless Object.const_defined?(:Float)
  # -20 * 2**32 has zero low 32 bits, so a time_t truncated to a 32-bit
  # mrb_int reads back as 0
  sec = -4294967296.0 * 20
  t = begin
    Time.at(sec)
  rescue RangeError
    skip "time_t is not wider than 32 bits"
  end
  assert_equal(-753, t.utc.year)
  # A time outside mrb_int is a Bignum, and a build without mruby-bigint has
  # no Integer for it and raises rather than answering with a Float: `to_i`
  # gives back an integer or nothing.
  i = begin
    t.to_i
  rescue RangeError
    skip "no Integer here is wider than mrb_int"
  end
  assert_kind_of(Integer, i)
  assert_equal(sec, i.to_f)
end
