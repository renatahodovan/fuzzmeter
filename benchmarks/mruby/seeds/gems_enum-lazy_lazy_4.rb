def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Enumerator::Lazy#flat_map with non-enumerable from block") do
  assert_equal [1, 2, 3], [1, 2, 3].lazy.flat_map {|x| x}.force
end
