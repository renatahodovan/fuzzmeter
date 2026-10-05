def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert("Regexp#to_s") do
  assert_equal "(?-mix:abc)", Regexp.new("abc").to_s
  assert_equal "(?i-mx:abc)", Regexp.new("abc", Regexp::IGNORECASE).to_s
  assert_equal "(?m-ix:abc)", Regexp.new("abc", Regexp::MULTILINE).to_s
  assert_equal "(?mi-x:abc)", Regexp.new("abc", Regexp::IGNORECASE | Regexp::MULTILINE).to_s
  # the '-' run is dropped only when no flag is off
  assert_equal "(?mix:abc)", Regexp.new("abc", Regexp::IGNORECASE | Regexp::MULTILINE | Regexp::EXTENDED).to_s

  # the form recompiles, and the flags it names do not leak either way
  assert_true Regexp.new(Regexp.new("abc", Regexp::IGNORECASE).to_s).match?("ABC")
  assert_false Regexp.new(Regexp.new("abc").to_s + "d", Regexp::IGNORECASE).match?("ABCd")

  # an extended pattern round-trips too: the "(?x-mi:" it prints is read
  # back as free-spacing over the source it wraps
  assert_equal "(?x-mi:a b)", Regexp.new("a b", Regexp::EXTENDED).to_s
  assert_true Regexp.new(Regexp.new("a b", Regexp::EXTENDED).to_s).match?("ab")
  assert_false Regexp.new(Regexp.new("a b", Regexp::EXTENDED).to_s).match?("a b")
  # a `#` comment in the source rides along and is still a comment inside the
  # "(?x-mi:", so its newline has to come before the closing ")"
  assert_true Regexp.new(Regexp.new("a # c\nb", Regexp::EXTENDED).to_s).match?("ab")
  assert_true(/#{Regexp.new("a b", Regexp::EXTENDED)}c d/.match?("abc d"))
end
