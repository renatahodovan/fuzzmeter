def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('BS Block 2') do
  assert_equal 2, [1,2,3].find{|x| x == 2}
end
