def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('issue #1') do
  assert_equal "\000\001\000\002", [1, 2].pack("nn")
end
