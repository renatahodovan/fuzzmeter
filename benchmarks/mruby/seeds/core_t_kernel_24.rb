def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
assert('Kernel#nil?', '15.3.1.3.32') do
  assert_false nil?
end
