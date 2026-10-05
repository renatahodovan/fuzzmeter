def assert(*a)
  yield
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
class StringMatchIsALiar
  def is_a?(klass)
    true
  end
end
class StringMatchClassLiar
  def class
    Regexp
  end
end
assert("String#sub / #gsub / #scan / #split with a non-Regexp pattern raise TypeError") do
  # The same check `match` uses, so the naming matches: nil, true and false by
  # value, everything else by class.
  [
    ["nil", nil], ["true", true], ["false", false],
    ["Symbol", :b], ["Integer", 1], ["Array", []],
  ].each do |name, pat|
    message = "wrong argument type #{name} (expected Regexp)"
    assert_raise_with_message(TypeError, message) { "abc".sub(pat, "X") }
    assert_raise_with_message(TypeError, message) { "abc".gsub(pat, "X") }
    assert_raise_with_message(TypeError, message) { "abc".sub(pat) { "X" } }
    assert_raise_with_message(TypeError, message) { "abc".gsub(pat) { "X" } }
    assert_raise_with_message(TypeError, message) { "abc".scan(pat) }
    # split delegates nil to the core implementation instead of raising.
    assert_raise_with_message(TypeError, message) { "abc".split(pat) } unless pat.nil?
  end

  # An argument claiming to be a Regexp through `is_a?` or `class` is still
  # rejected, and still named by its real class.  `split` routes nil and String
  # patterns to the core implementation, so it has to reach the same check
  # without asking the argument what it is.
  liar = StringMatchIsALiar.new
  assert_raise_with_message(TypeError, "wrong argument type StringMatchIsALiar (expected Regexp)") do
    "abc".sub(liar, "X")
  end
  assert_raise_with_message(TypeError, "wrong argument type StringMatchIsALiar (expected Regexp)") do
    "abc".split(liar)
  end
  class_liar = StringMatchClassLiar.new
  assert_raise_with_message(TypeError, "wrong argument type StringMatchClassLiar (expected Regexp)") do
    "abc".gsub(class_liar, "X")
  end
  assert_raise_with_message(TypeError, "wrong argument type StringMatchClassLiar (expected Regexp)") do
    "abc".split(class_liar)
  end

  # A Symbol answers `match`, which the block form of `sub` used to reach: it
  # matched with the operands reversed and returned a string built from the
  # symbol's name instead of raising.
  assert_raise_with_message(TypeError, "wrong argument type Symbol (expected Regexp)") do
    "ab".sub(:xaby) { "Z" }
  end
end
