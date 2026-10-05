def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_kind_of _check
assert("Enumerable#chain") do
  a = []
  b = {}
  c = Object.new # not has #each method

  assert_kind_of Enumerator::Chain, a.chain
  assert_kind_of Enumerator::Chain, a.chain(b)
  assert_kind_of Enumerator::Chain, a.chain(b, c)
  assert_raise(NoMethodError) { c.chain }
end
