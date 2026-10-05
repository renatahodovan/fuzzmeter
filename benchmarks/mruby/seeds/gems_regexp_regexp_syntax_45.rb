def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
assert("Regexp - case insensitive character class") do
  # /i used to be folded in only where a single literal was emitted, so a
  # character class ignored it entirely.
  assert_true(/[abc]/i.match?("A"))
  assert_true(/[a-c]/i.match?("A"))
  assert_true(/[A-C]/i.match?("a"))
  assert_true(/[a-c]+/i.match?("AB"))
  assert_true Regexp.new("[a-c]", Regexp::IGNORECASE).match?("A")
  # A negated class matched what it had to reject, which is a false positive.
  assert_false(/[^a-c]/i.match?("A"))
  assert_false(/[^A-C]/i.match?("a"))
  assert_true(/[^a-c]/i.match?("d"))
  # Folding must not widen the class beyond the ASCII letters.
  assert_false(/[a-c]/i.match?("D"))
  assert_false(/[\[]/i.match?("{"))  # `[` and `{` are 32 apart but are not a case pair
  assert_false(/[@]/i.match?("`"))
end
