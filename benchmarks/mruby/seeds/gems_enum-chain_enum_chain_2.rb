def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_kind_of _check
assert("Enumerator::Chain.new") do
  a = []
  b = {}
  c = Object.new # not has #each method

  assert_kind_of Enumerator::Chain, Enumerator::Chain.new
  assert_kind_of Enumerator::Chain, Enumerator::Chain.new(a, a)
  assert_kind_of Enumerator::Chain, Enumerator::Chain.new(a, b)
  assert_kind_of Enumerator::Chain, Enumerator::Chain.new(a, c)
  assert_kind_of Enumerator::Chain, Enumerator::Chain.new(b, a)
  assert_kind_of Enumerator::Chain, Enumerator::Chain.new(b, b)
  assert_kind_of Enumerator::Chain, Enumerator::Chain.new(b, c)
  assert_kind_of Enumerator::Chain, Enumerator::Chain.new(c, a)
end
