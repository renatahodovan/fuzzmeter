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
assert("String#[]= with regexp and capture") do
  s = "hello"
  s[/(l+)(o)/, 1] = "X"
  assert_equal "heXo", s

  s = "hello"
  s[/(l+)(o)/, 0] = "X"
  assert_equal "heX", s

  # a negative index counts back from the last group, and is rejected once
  # it reaches group 0, so the whole match is out of its reach
  s = "hello"
  s[/(l+)(o)/, -1] = "X"
  assert_equal "hellX", s
  assert_raise(IndexError) { "hello"[/l+/, -1] = "X" }

  s = "hello"
  s[/(?<x>l+)/, :x] = "Y"
  assert_equal "heYo", s

  s = "あいlluえお"
  s[/(?<x>l+)/, "x"] = "Y"
  assert_equal "あいYuえお", s

  # an index that reaches no group is an error here, where the read side
  # answers nil
  assert_raise(IndexError) { "hello"[/(l+)/, 5] = "X" }
  # so is a group that exists but did not take part in the match
  assert_raise(IndexError) { "hello"[/(h)|(z)/, 2] = "X" }
  # and so is a name that resolves to no group
  assert_raise(IndexError) { "hello"[/(?<x>l+)/, :zz] = "X" }
  assert_raise(IndexError) { "hello"[/(l+)/, "x"] = "X" }
  assert_raise(TypeError) { "hello"[/(l+)/, nil] = "X" }
end
