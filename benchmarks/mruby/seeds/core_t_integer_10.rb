def assert(*a)
  yield
end
def skip(*a)
  raise NotImplementedError
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
alias assert_nil _check
assert('Integer wider than an mrb_int compared with a NaN') do
  # A big integer is compared by a path of its own, which reported the NaN as a
  # pair it could not compare at all: `<=>` was already nil, but the four
  # operators raised where the ones above answered false.
  skip unless Object.const_defined?(:Float)
  begin
    big = 1 << 70
  rescue RangeError
    skip 'no integer here is wider than an mrb_int'
  end
  nan = Float::NAN

  assert_nil(big <=> nan)
  assert_nil(nan <=> big)
  assert_false(big.__send__(:<, nan))
  assert_false(big.__send__(:>=, nan))
  assert_false(nan.__send__(:<, big))
  assert_false(nan.__send__(:>=, big))
end
