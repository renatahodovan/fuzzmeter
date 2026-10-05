def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
assert('NilClass#nil?', '15.2.4.3.4') do
  assert_true nil.nil?
end
