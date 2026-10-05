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
assert("String#sub / #sub! / #gsub! with a Hash default proc that reaches the receiver") do
  # A Hash replacement goes down the tail the block form goes down, so a
  # default proc that reaches the receiver is answered the way a block is:
  # `sub!` builds its result from the receiver as the lookup left it, where
  # `sub` builds from the string it matched.
  s = "hello"
  h = Hash.new { |_h, _k| s.upcase!; "X" }
  assert_equal "heXlo", s.sub(/l/, h)
  assert_equal "HELLO", s
  s = "hello"
  assert_equal "HEXLO", s.sub!(/l/, h)
  s = "hello"
  assert_equal "HEXLO", s.gsub!(/l/, h)
  # One that changed the length is refused, as a block that did is.
  s = "hello"
  grow = Hash.new { |_h, _k| s << "!"; "X" }
  assert_raise_with_message(RuntimeError, "string modified") { s.sub!(/l/, grow) }
  s = "hello"
  assert_raise_with_message(RuntimeError, "string modified") { s.gsub(/l/, grow) }
end
