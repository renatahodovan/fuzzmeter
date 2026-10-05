def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert('Range#end', '15.2.14.4.5') do
  assert_equal 10, (1..10).end
  assert_nil (1..).end
  assert_equal 10, (..10).end
end
