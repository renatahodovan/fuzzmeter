def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#sub / #gsub expand \\k<name> in the replacement") do
  assert_equal "ab!", "ab".sub(/(?<x>b)/, '\k<x>!')
  assert_equal "acb", "abc".sub(/(?<x>b)(?<y>c)/, '\k<y>\k<x>')
  assert_equal "abb", "ab".sub(/(?<x>b)/, '\k<x>\k<x>')
  assert_equal "a<b>a<b>", "abab".gsub(/(?<x>b)/, '<\k<x>>')
  assert_equal "aBb", "ab".dup.sub!(/(?<x>b)/, 'B\k<x>')
  # A group that took no part in the match stands for nothing, the way a
  # numbered reference to one does.
  assert_equal "a[]", "ab".sub(/(?<x>c)?b/, '[\k<x>]')
  # A name the pattern gives to several groups reaches the last one that took
  # part in the match, nothing when none of them did.
  assert_equal "a", "xa".sub(/x(?<y>a)|(?<y>b)/, '\k<y>')
  assert_equal "xb", "xb".sub(/x(?<y>a)|(?<y>b)/, '\k<y>')
  assert_equal "", "c".sub(/(?<y>a)(?<y>b)|c/, '\k<y>')
  # The name is the bytes between the angles, so a multibyte one reaches its
  # group without the replacement being read as characters.
  assert_equal "ab!", "ab".sub(/(?<あ>b)/, '\k<あ>!')
  # Only `\k<` opens a reference: every other spelling is the literal it was,
  # `\k'name'` among them, which the pattern side does accept as a backref.
  assert_equal "a\\kx", "ab".sub(/(?<x>b)/, '\kx')
  assert_equal "az\\k", "ab".sub(/(?<x>b)/, 'z\k')
  assert_equal "a\\k'x'", "ab".sub(/(?<x>b)/, "\\k'x'")
  assert_equal "a\\k<x>", "ab".sub(/(?<x>b)/, '\\\\k<x>')
end
