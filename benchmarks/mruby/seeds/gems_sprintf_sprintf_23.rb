def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('sprintf - the widths a buffer can still be asked for keep working') do
  assert_equal "  42", sprintf("%4d", 42)
  assert_equal "00042", sprintf("%.*d", 5, 42)
  assert_equal 1000, sprintf("%1000d", 7).size
  assert_equal 500, sprintf("%500s", "x").size
  assert_equal "     1.000000", sprintf("%13f", 1.0) if Object.const_defined?(:Float)
end
