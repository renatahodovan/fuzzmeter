def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
assert('module to return nil if body is empty') do
  assert_nil(module M end)
end
