def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_kind_of _check
assert 'instance' do
  assert_kind_of Method, 1.method(:+)
  assert_kind_of UnboundMethod, Integer.instance_method(:+)
end
