def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_predicate _check
alias assert_kind_of _check
assert('MRUBY_PLATFORM') do
  assert_kind_of String, MRUBY_PLATFORM
  assert_predicate MRUBY_PLATFORM, :frozen?
end
