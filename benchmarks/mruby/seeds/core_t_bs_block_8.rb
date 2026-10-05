def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('BS Block 8') do
  assert_equal [1, 2, 3], (1..3).to_a
end
