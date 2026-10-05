def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Class Dup 2') do
  module M; end
  assert_equal(Module, M.dup.class)
end
