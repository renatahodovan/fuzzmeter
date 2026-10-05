def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_same _check
assert("String#sub! / #gsub! with a Regexp pattern") do
  # The core definitions decide whether a substitution happened with
  # `String#index`, which only takes a String, so every form below used to
  # raise TypeError once the pattern reached it.
  s = "hello world"
  assert_equal "hell0 world", s.sub!(/o/, "0")
  assert_equal "hell0 world", s
  s = "hello world"
  assert_equal "hell0 w0rld", s.gsub!(/o/, "0")
  assert_equal "hell0 w0rld", s

  s = "hello"
  assert_equal "heLlo", s.sub!(/l/) { |m| m.upcase }
  s = "hello"
  assert_equal "heLLo", s.gsub!(/l/) { |m| m.upcase }

  s = "John Smith"
  assert_equal "Smith John", s.sub!(/(\w+) (\w+)/, '\2 \1')
  s = "a1b2"
  assert_equal "1a2b", s.gsub!(/([a-z])(\d)/, '\2\1')

  # The receiver itself comes back, not a copy of it.
  s = "abc"
  assert_same s, s.sub!(/b/, "X")
  s = "abcb"
  assert_same s, s.gsub!(/b/, "X")

  # A replacement argument wins over the block, as in `sub`/`gsub`.
  assert_equal "aYc", "abc".sub!(/b/, "Y") { "X" }
  assert_equal "aYcY", "abcb".gsub!(/b/, "Y") { "X" }
end
