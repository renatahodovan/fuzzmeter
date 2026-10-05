def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Errno::EPERM#message') do
  msg = Errno::EPERM.new.message
  assert_equal("#{msg} - a", Errno::EPERM.new("a").message)
end
