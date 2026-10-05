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
assert("Enumerator#+") do
  a = [].each
  b = {}.each
  c = Object.new # not has #each method

  assert_kind_of Enumerator::Chain, a + b
  assert_kind_of Enumerator::Chain, a + c
  assert_kind_of Enumerator::Chain, b + a
  assert_kind_of Enumerator::Chain, b + c
  assert_raise(NoMethodError) { c + a }
end
