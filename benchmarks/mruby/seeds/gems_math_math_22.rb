def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_float _check
assert('Math.atan2') do
  assert_float(+0.0, Math.atan2(+0.0, +0.0))
  assert_float(-0.0, Math.atan2(-0.0, +0.0))
  assert_float(+Math::PI, Math.atan2(+0.0, -0.0))
  assert_float(-Math::PI, Math.atan2(-0.0, -0.0))

  assert_float(0, Math.atan2(0, 1))
  assert_float(Math::PI / 4, Math.atan2(1, 1))
  assert_float(Math::PI / 2, Math.atan2(1, 0))

  inf = Float::INFINITY
  skip "Math.atan2() return NaN" if Math.atan2(+inf, -inf).nan?
  expected = 3.0 * Math::PI / 4.0
  assert_float(+expected, Math.atan2(+inf, -inf))
  assert_float(-expected, Math.atan2(-inf, -inf))
  expected = Math::PI / 4.0
  assert_float(+expected, Math.atan2(+inf, +inf))
  assert_float(-expected, Math.atan2(-inf, +inf))
end
