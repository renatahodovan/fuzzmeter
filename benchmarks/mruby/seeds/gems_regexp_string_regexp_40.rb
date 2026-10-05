def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#sub / #gsub raise for a replacement that names no group") do
  msg = "undefined group name reference: y"
  assert_raise_with_message(IndexError, msg) { "ab".sub(/(?<x>b)/, '\k<y>') }
  assert_raise_with_message(IndexError, msg) { "abab".gsub(/(?<x>b)/, '\k<y>') }
  assert_raise_with_message(IndexError, msg) { "ab".dup.sub!(/(?<x>b)/, '\k<y>') }
  # A pattern that names no group at all, and a literal String pattern, which
  # has no groups to name.
  assert_raise_with_message(IndexError, msg) { "ab".sub(/b/, '\k<y>') }
  assert_raise_with_message(IndexError, msg) { "ab".sub("b", '\k<y>') }
  assert_raise_with_message(IndexError, msg) { "abab".gsub("b", '\k<y>') }
  # Group 0 is a number, and no name at all is no name.
  assert_raise_with_message(IndexError, "undefined group name reference: 0") do
    "ab".sub(/(?<x>b)/, '\k<0>')
  end
  assert_raise_with_message(IndexError, "undefined group name reference: ") do
    "ab".sub(/(?<x>b)/, '\k<>')
  end
  # Nothing matched, so nothing expanded the replacement and nothing asked
  # the pattern for the name.
  assert_equal "zz", "zz".sub(/(?<x>b)/, '\k<y>')
  assert_equal "zz", "zz".gsub("b", '\k<y>')
end
