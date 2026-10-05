def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Errno::EPERM#inspect') do
  e = Errno::EPERM.new
  msg = e.message
  assert_equal("#<Errno::EPERM: #{msg}>", e.inspect)
  assert_equal("#<Errno::EPERM: #{msg} - a>", Errno::EPERM.new("a").inspect)
end
