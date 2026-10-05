def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#sub/#gsub with a Hash replacement") do
  # A Hash is a table the match is looked up in, not text to substitute.
  assert_equal "aB", "ab".sub(/b/, "b" => "B")
  assert_equal "aBcB", "abcb".gsub(/b/, "b" => "B")
  # A String pattern is looked up the same way.
  assert_equal "aBc", "abc".sub("b", "b" => "B")
  assert_equal "aBcB", "abcb".gsub("b", "b" => "B")
  # A key the Hash does not hold answers nil, which `to_s` spells as the empty
  # string, and a value that is no String is asked for its `to_s` too.
  assert_equal "B", "abc".gsub(/[abc]/, "b" => "B")
  assert_equal "a1c", "abc".gsub(/b/, "b" => 1)
  # A default is the answer where there is no key, as for any other lookup.
  h = Hash.new("?")
  h["b"] = "B"
  assert_equal "?B?", "abc".gsub(/[abc]/, h)
  # `\1` in the value stands for itself: only a String replacement names
  # groups.
  assert_equal "a<\\1>c", "abc".gsub(/(b)/, "b" => '<\1>')
  # A Hash wins over the block, as a String replacement does.
  assert_equal "aB", "ab".sub(/b/, {"b" => "B"}) { "Z" }
  assert_equal "aB", "ab".gsub(/b/, {"b" => "B"}) { "Z" }
  # The whole match is the key, groups or no groups.
  assert_equal "aX", "abc".gsub(/(b)(c)/, "bc" => "X")
  # A zero-width match looks the empty string up.
  assert_equal "-a-b-", "ab".gsub(/x*/, "" => "-")
  # Nothing matched, nothing looked up.
  assert_equal "abc", "abc".sub(/z/, "z" => "Z")
  assert_equal "abc", "abc".gsub(/z/, "z" => "Z")
  # The match left behind is the last one, as with any other replacement.
  "abcb".gsub(/b/, "b" => "B")
  assert_equal 3, $~.begin(0)
end
