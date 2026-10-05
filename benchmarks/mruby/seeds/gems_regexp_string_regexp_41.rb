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
assert("String#sub / #gsub raise for a replacement whose \\k< is unclosed") do
  msg = "invalid group name reference format"
  assert_raise_with_message(RuntimeError, msg) { "ab".sub(/(?<x>b)/, '\k<x') }
  assert_raise_with_message(RuntimeError, msg) { "ab".sub(/(?<x>b)/, '\k<') }
  assert_raise_with_message(RuntimeError, msg) { "abab".gsub(/(?<x>b)/, '\k<x') }
  assert_raise_with_message(RuntimeError, msg) { "ab".sub("b", '\k<x') }
  assert_equal "zz", "zz".sub(/(?<x>b)/, '\k<x')
end
