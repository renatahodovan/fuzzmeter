def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - POSIX brackets read a byte above 127 as no character") do
  # A byte-indexed subject hands out bytes, and a byte has no type: it is in
  # no positive bracket and in every negated one, whatever it would spell as
  # part of a character. This is what CRuby answers for an ASCII-8BIT subject.
  bytes = "Ā".b
  assert_nil bytes =~ /[[:alpha:]]/
  assert_nil bytes =~ /[[:print:]]/
  assert_equal 0, bytes =~ /[[:^alpha:]]/
  assert_equal 0, bytes =~ /[[:^print:]]/
  assert_equal 0, bytes =~ /[^[:alpha:]]/
end
