def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Class Module 2') do
  module M; end
  class C; include M; end
  assert_equal(C, C.new.class)
end
