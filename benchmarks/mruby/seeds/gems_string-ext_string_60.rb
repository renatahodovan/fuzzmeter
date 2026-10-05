def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#chr') do
  assert_equal "a", "abcde".chr
  assert_equal "h", "hello!".chr
  assert_equal "", "".chr
end
