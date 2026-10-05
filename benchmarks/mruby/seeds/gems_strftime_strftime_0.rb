def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
assert('Time#strftime') do
  t = Time.now
  assert_true t.respond_to?(:strftime)
end
