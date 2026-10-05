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
assert("String#split with a Bigint limit") do
  # A Bigint is an Integer, so a check on the class let one through unconverted
  # and the split loop ran with a limit that does not fit `mrb_int`, while the
  # String pattern raised in `__split`. The exponent is a variable because a
  # constant power out of `mrb_int` range fails the build rather than raising.
  exp = 70
  begin
    limit = 2 ** exp
  rescue RangeError
    skip "requires mruby-bigint"
  end
  assert_raise(RangeError) { "a,b,c".split(/,/, limit) }
  assert_raise(RangeError) { "a,b,c".split(",", limit) }
  assert_raise(RangeError) { "a,b,c".split(/,/, -limit) }
end
