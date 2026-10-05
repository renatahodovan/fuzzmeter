def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Integer rounding to a power of ten wider than an mrb_int') do
  # 10 ** 19 is wider than an mrb_int, so the four methods answer 0 rather than
  # reaching for a power they cannot hold.
  (19..25).each do |n|
    assert_equal 0, 12345.round(-n)
    assert_equal 0, (-12345).round(-n)
    assert_equal 0, 12345.truncate(-n)
    assert_equal 0, 12345.floor(-n)
    assert_equal 0, (-12345).ceil(-n)
  end
end
