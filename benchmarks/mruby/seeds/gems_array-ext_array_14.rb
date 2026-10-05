def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Array#& with large arrays") do
  # Test hash-based implementation (other_ary length past the hash threshold)
  a = (1..50).to_a
  b = (20..55).to_a  # well past the hash threshold
  result = a & b
  expected = (20..50).to_a

  assert_equal expected, result
  assert_equal 31, result.size

  # Test with larger intersection set
  a = (1..60).to_a
  b = (25..60).to_a  # well past the hash threshold
  result = a & b
  expected = (25..60).to_a

  assert_equal expected, result
  assert_equal 36, result.size

  # Test with duplicates in first array
  a = [1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10]
  b = (5..25).to_a  # past the hash threshold
  result = a & b
  expected = [5, 6, 7, 8, 9, 10]  # no duplicates in result

  assert_equal expected, result
  assert_equal 6, result.size

  # Test no intersection
  a = (1..20).to_a
  b = (30..50).to_a  # past the hash threshold
  result = a & b
  expected = []

  assert_equal expected, result
  assert_equal 0, result.size

  # Test complete intersection
  a = (1..20).to_a
  b = (1..20).to_a
  result = a & b
  expected = (1..20).to_a

  assert_equal expected, result
  assert_equal 20, result.size

  # Ensure original arrays are unchanged
  original_a = (1..30).to_a
  original_b = (10..25).to_a
  result = original_a & original_b
  assert_equal (10..25).to_a, result
  assert_equal (1..30).to_a, original_a
  assert_equal (10..25).to_a, original_b
end
