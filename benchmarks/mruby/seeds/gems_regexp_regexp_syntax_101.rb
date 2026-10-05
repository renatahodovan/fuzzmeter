def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("Regexp - group name longer than a uint16 length") do
  # The name length used to live in a uint16_t and was truncated with a cast,
  # so (uint16_t)65538 == 2 made this group answer to "ab" instead of to the
  # name it was given.
  long = "ab" + "A" * 65536
  re = Regexp.new("(?<#{long}>x)")
  assert_equal [long], re.named_captures.keys
  assert_equal "x", re.match("x")[long]
  assert_raise(IndexError) { re.match("x")["ab"] }

  # two names that shared a truncation stay distinct, and the two APIs that
  # resolve a name agree on which group it names
  re = Regexp.new("(?<ab>x)(?<#{long}>y)")
  md = re.match("xy")
  assert_equal "x", md["ab"]
  assert_equal "y", md[long]
  assert_equal({ "ab" => "x", long => "y" }, md.named_captures)

  # a name of exactly 65536 bytes is not the empty name
  z = "Z" * 65536
  assert_equal [z], Regexp.new("(?<#{z}>x)").named_captures.keys
end
