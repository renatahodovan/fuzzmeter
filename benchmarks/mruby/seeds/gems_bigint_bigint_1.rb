def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert 'Bigint ==' do
  n = 1<<64

  # A Bigint receiver used to be read as a plain `mrb_int`, so `==` compared
  # the low bits of the magnitude instead of the number itself.
  assert_false n == 0
  assert_false n + 5 == 5
  assert_false n - 1 == -1
  assert_false(-(n + 5) == 5)
  assert_false (1<<160) + 5 == 5
  assert_false (1<<192) + 5 == 5
  assert_false n.zero?
  assert_false [n].include?(0)

  assert_true n == 1<<64
  assert_false n == 1<<65
  assert_false n == -n
  assert_false 5 == n + 5

  assert_false n == 'x'
  assert_false n == nil

  if Object.const_defined?(:Float)
    assert_true (1<<70) == (2.0**70)
    assert_false (1<<70) == (2.0**71)

    # A Float argument used to be compared by rounding the big integer to a
    # Float, so every neighbour within half an ULP answered equal.
    assert_false (1<<70) + 1 == (2.0**70)
    assert_false (1<<70) - 1 == (2.0**70)
    assert_false(-((1<<70) + 1) == (-2.0**70))
    assert_true(-(1<<70) == (-2.0**70))

    # Infinity and NaN reach the same comparison and have no integer part.
    assert_false (1<<70) == (1.0/0.0)
    assert_false (1<<70) == (-1.0/0.0)
    assert_false (1<<70) == (0.0/0.0)

    # A Float whose integer part an `mrb_int` holds, zero included, is carried
    # over as one rather than built into a big integer.
    assert_false (1<<70) == 0.0
    assert_false (1<<70) == -0.0
    assert_false (1<<70) == 0.5
    assert_false (1<<70) == 1.5
    assert_false(-(1<<70) == -0.5)

    # ...and every one of them written the other way round. `Float#==` had no
    # arm for a big integer, so it fell through to false and the two
    # directions disagreed about an equal pair.
    assert_true (2.0**70) == (1<<70)
    assert_false (2.0**71) == (1<<70)
    assert_true(-2.0**70 == -(1<<70))
    assert_false (2.0**70) == (1<<70) + 1
    assert_false (2.0**70) == (1<<70) - 1
    assert_false(-2.0**70 == -((1<<70) + 1))
    assert_false (1.0/0.0) == (1<<70)
    assert_false (0.0/0.0) == (1<<70)
    assert_false 0.5 == (1<<70)
  end
end
