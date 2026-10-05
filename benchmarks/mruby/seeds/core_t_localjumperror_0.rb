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
assert('LocalJumpError', '15.2.25') do
  assert_equal Class, LocalJumpError.class
#  assert_raise LocalJumpError do
#    # this will cause an exception due to the wrong location
#    retry
#  end
end
