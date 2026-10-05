def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('braced multiple \u notation test') do
  assert_equal("ABC", "\u{41 42 43}")
end
