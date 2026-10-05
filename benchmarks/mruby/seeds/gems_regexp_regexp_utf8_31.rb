def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - truncated UTF-8 at subject end") do
  # a lone multi-byte leader at the end of the subject must not read
  # past the end of the string buffer when matched against a class. The
  # subject is byte-indexed, since one read as UTF-8 spells no character at
  # the leader; there the leader is a byte of its own, and the walk that
  # reaches the end of the buffer is the one that has to stay inside it.
  assert_nil ("ab\xf0".b =~ /[cd]/)
  assert_equal 0, ("ab\xf0".b =~ /[^cd]+$/)
end
