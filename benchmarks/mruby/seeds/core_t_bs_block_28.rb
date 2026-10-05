def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('BS Block 28') do
  assert_equal(10) do
    3.times{
      break 10
    }
  end
end
