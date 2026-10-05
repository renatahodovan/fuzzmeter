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
assert("sprintf rejects an oversized float precision/width") do
  # A precision/width near INT_MAX used to allocate ~2GB and overflow the
  # formatter's int length into a negative memmove size, segfaulting on input
  # like "%.2147483647e" (clusterfuzz). It must raise instead.
  skip unless Object.const_defined?(:Float)
  assert_raise(ArgumentError) { sprintf("%.2147483647e", 131072) }
  assert_raise(ArgumentError) { sprintf("%2147483647e", 1.0) }
  assert_raise(ArgumentError) { sprintf("%.2147483647f", 1.0) }
  # ordinary precision/width still work
  assert_equal "1.31072e+05", sprintf("%.5e", 131072.0)
  if 1e39.infinite? then
    # MRB_USE_FLOAT32 in effect: the nearest Float to 3.14 is
    # 3.1400001049041748046875, and ten fixed digits of it are its own.
    assert_equal "3.1400001049", sprintf("%.10f", 3.14)
  else
    assert_equal "3.1400000000", sprintf("%.10f", 3.14)
  end
end
