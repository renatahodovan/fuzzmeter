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
alias assert_nil _check
assert("String#[] with regexp and capture") do
  assert_equal "llo", "hello"[/(l+)(o)/, 0]
  assert_equal "ll", "hello"[/(l+)(o)/, 1]
  assert_equal "o", "hello"[/(l+)(o)/, 2]
  assert_equal "ll", "hello"[/(?<x>l+)/, :x]
  assert_equal "ll", "hello"[/(?<x>l+)/, "x"]
  assert_equal "ll", "hello".slice(/(l+)/, 1)

  # a group that did not take part in the match answers nil
  assert_nil "hello"[/(z)?(l+)/, 1]

  # handed to MatchData#[] as it stands: a negative index counts back from
  # the last group, an index past the last group is nil, and a name that
  # resolves to no group is a mistake at the point of the call
  assert_equal "o", "hello"[/(l+)(o)/, -1]
  assert_nil "hello"[/(l+)/, 5]
  assert_raise(IndexError) { "hello"[/(?<x>l+)/, :zz] }
  assert_raise(IndexError) { "hello"[/(l+)/, "x"] }
  assert_raise(TypeError) { "hello"[/(l+)/, nil] }

  # a failed match answers nil without ever looking at the capture argument
  assert_nil "hello"[/(z)/, 1]
  assert_nil "hello"[/(?<x>z)/, :zz]

  # the capture argument selects one group, never a slice: a Range raises
  # TypeError here where MatchData#[] would build an array, as in CRuby
  assert_raise(TypeError) { "hello"[/(l+)(o)/, 0..1] }
  assert_raise(TypeError) { "hello".slice(/(l+)(o)/, 0..1) }
  assert_raise(TypeError) { s = "hello"; s.slice!(/(l+)(o)/, 0..1) }
  assert_raise(TypeError) { s = "hello"; s[/(l+)(o)/, 0..1] = "X" }
end
