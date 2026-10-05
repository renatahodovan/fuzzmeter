def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert 'Bigint eql?' do
  n = 1<<70

  assert_true n.eql?(1<<70)
  assert_false n.eql?(1<<71)
  assert_false n.eql?(0)
  assert_false n.eql?(-n)

  assert_false n.eql?('x')
  assert_false n.eql?(nil)

  # `eql?` compares class as well as value, so an equal Float is not eql? to a
  # big integer even though `==` holds between the two.
  if Object.const_defined?(:Float)
    assert_false n.eql?(2.0**70)
    assert_true n == (2.0**70)
    assert_false (2.0**70).eql?(n)
    assert_true (2.0**70) == n
  end
end
