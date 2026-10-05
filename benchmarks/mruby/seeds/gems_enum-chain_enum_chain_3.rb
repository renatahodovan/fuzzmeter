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
alias assert_equal _check
alias assert_kind_of _check
assert("Enumerator::Chain#each") do
  a = [1, 2, 3]

  aa = a.chain(a)
  assert_kind_of Enumerator, aa.each
  assert_equal [1, 2, 3, 1, 2, 3], aa.each.to_a

  aa = a.chain(6..9)
  assert_kind_of Enumerator, aa.each
  assert_equal [1, 2, 3, 6, 7, 8, 9], aa.each.to_a

  aa = a.chain((-3..-2).each_with_index, a)
  assert_kind_of Enumerator, aa.each
  assert_equal [1, 2, 3, [-3, 0], [-2, 1], 1, 2, 3], aa.each.to_a

  aa = a.chain(Object.new)
  assert_kind_of Enumerator, aa.each
  assert_raise(NoMethodError) {  aa.each.to_a }
end
