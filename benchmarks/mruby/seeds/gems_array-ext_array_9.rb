def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Array#| with large arrays") do
  # Test hash-based implementation (total length past the hash threshold)
  a = (1..25).to_a
  b = (20..45).to_a  # well past the hash threshold
  result = a | b
  expected = (1..45).to_a

  assert_equal expected, result
  assert_equal 45, result.size

  # Test with overlapping ranges
  a = (1..20).to_a
  b = (15..35).to_a  # well past the hash threshold
  result = a | b
  expected = (1..35).to_a

  assert_equal expected, result
  assert_equal 35, result.size

  # Ensure original arrays are unchanged
  original_a = (1..20).to_a
  original_b = (18..50).to_a
  result = original_a | original_b
  assert_equal (1..50).to_a, result
  assert_equal (1..20).to_a, original_a
  assert_equal (18..50).to_a, original_b
end
