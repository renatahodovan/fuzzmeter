def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert('Integer comparison with a Float at the ends of the mrb_int range') do
  # The far ends are where the neighbouring Floats stand furthest apart, and
  # where the bounds the comparison tests against are themselves built. Both
  # ends come from arithmetic for the reason the pair above does.
  #
  # A narrower mrb_int leaves the shift outside the range these name, and the
  # two cases part the same way as above: with mruby-bigint the assertions
  # still hold, answered by mrb_bint_cmp() rather than by the bounds, and
  # without it the shift raises and this skips.
  skip unless Object.const_defined?(:Float)
  begin
    half = 1 << 62
  rescue RangeError
    skip 'an mrb_int here is narrower than 64 bits'
  end
  imin = -half - half             # the least mrb_int, which is exact as a Float
  imax = half - 1 + half          # the greatest, which is not
  fmin = -(2.0 ** 63)
  fmax = 2.0 ** 63
  inf = 1.0 / 0.0

  assert_true(imin == fmin)
  assert_equal(0, imin <=> fmin)
  assert_equal(1, (imin + 3) <=> fmin)
  assert_true((imin + 3) > fmin)
  assert_false(imax == fmax)
  assert_equal(-1, imax <=> fmax)
  assert_true(imax < fmax)
  assert_true(imax < inf)
  assert_true(imin > -inf)
end
