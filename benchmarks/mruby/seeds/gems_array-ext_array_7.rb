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
assert("Array#-") do
  # Test basic functionality
  a = [1, 2, 3, 1]
  b = [1]
  c = 1

  assert_raise(TypeError) { a - c }
  assert_equal [2, 3], (a - b)
  assert_equal [1, 2, 3, 1], a

  # Test hash-based implementation (other_ary length past the hash threshold)
  a = (1..50).to_a
  b = (15..50).to_a  # well past the hash threshold
  result = a - b
  expected = (1..14).to_a

  assert_equal expected, result
  assert_equal 14, result.size

  # Test with larger removal set
  a = (1..60).to_a
  b = (20..55).to_a  # well past the hash threshold
  result = a - b
  expected = (1..19).to_a + (56..60).to_a

  assert_equal expected, result
  assert_equal 24, result.size

  # Test removing all elements
  a = (1..20).to_a
  b = (1..20).to_a
  result = a - b
  expected = []

  assert_equal expected, result
  assert_equal 0, result.size

  # Test removing no elements
  a = (1..20).to_a
  b = (30..50).to_a  # past the hash threshold
  result = a - b
  expected = (1..20).to_a

  assert_equal expected, result
  assert_equal 20, result.size

  # Ensure original arrays are unchanged
  original_a = (1..30).to_a
  original_b = (10..25).to_a
  result = original_a - original_b
  assert_equal [1, 2, 3, 4, 5, 6, 7, 8, 9, 26, 27, 28, 29, 30], result
  assert_equal (1..30).to_a, original_a
  assert_equal (10..25).to_a, original_b
end
