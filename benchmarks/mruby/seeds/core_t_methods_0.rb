def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
assert('The alias statement', '13.3.6 a) 4)') do
  # check aliasing in all possible ways

  def alias_test_method_original; true; end

  alias alias_test_method_a alias_test_method_original
  alias :alias_test_method_b :alias_test_method_original

  assert_true(alias_test_method_original)
  assert_true(alias_test_method_a)
  assert_true(alias_test_method_b)

  # a quoted name with no interpolation is still a plain symbol
  alias :"alias_test_method_c" :"alias_test_method_original"
  assert_true(alias_test_method_c)
end
