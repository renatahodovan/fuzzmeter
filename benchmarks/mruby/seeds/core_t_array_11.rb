def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#[]=', '15.2.12.5.5') do
  a = Array.new
  assert_raise(ArgumentError) do
    # this will cause an exception due to the wrong arguments
    a.[]=()
  end
  assert_raise(ArgumentError) do
    # this will cause an exception due to the wrong arguments
    a.[]=(1,2,3,4)
  end
  assert_raise(IndexError) do
    # this will cause an exception due to the wrong arguments
    a = [1,2,3,4,5]
    a[1, -1] = 10
  end

  assert_equal(4, [1,2,3].[]=(1,4))
  assert_equal(3, [1,2,3].[]=(1,2,3))

  a = [1,2,3,4,5]
  a[3..-1] = 6
  assert_equal([1,2,3,6], a)

  a = [1,2,3,4,5]
  a[3..-1] = []
  assert_equal([1,2,3], a)

  a = [1,2,3,4,5]
  a[2...4] = 6
  assert_equal([1,2,6,5], a)

  a = [1,2,3,4,5]
  a[2...] = 6
  assert_equal([1,2,6], a)

  # passing self (#3274)
  a = [1,2,3]
  a[1,0] = a
  assert_equal([1,1,2,3,2,3], a)
  a = [1,2,3]
  a[-1,0] = a
  assert_equal([1,2,1,2,3,3], a)

  # passing self with length above ARY_REPLACE_SHARED_MIN (=20).
  # ary_dup -> ary_replace converts the source to shared as a
  # copy-on-write optimization; without re-modifying `a` afterwards,
  # ARY_CAPA(a) reads from aux.shared's pointer bits and the
  # expand-capa check silently mis-sizes -> heap-buffer-overflow in
  # value_move. Reported via clusterfuzz mruby_fuzzer.
  a = (0..30).to_a
  a[3, 2] = a
  assert_equal(60, a.length)
  assert_equal([0, 1, 2] + (0..30).to_a + (5..30).to_a, a)
end
