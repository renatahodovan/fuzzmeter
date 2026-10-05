def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
assert('BS Literal 3') do
  assert_false false
end
