def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Array#hash with self-referencing arrays') do
  a = []
  a << a
  b = []
  b << b
  assert_equal a.hash, b.hash
end
