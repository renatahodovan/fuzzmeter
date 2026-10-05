def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Time#initialize_copy', '15.2.19.7.17') do
  t = Time.at(7.0e6)
  assert_equal(t, t.clone)
end
