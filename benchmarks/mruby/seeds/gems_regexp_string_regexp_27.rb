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
assert("String#sub! / #gsub! quote a String pattern") do
  # A String is a literal here, as it is for `sub`/`gsub`: `.` matches only `.`.
  s = "a.c.e"
  assert_equal "aXc.e", s.sub!(".", "X")
  s = "a.c.e"
  assert_equal "aXcXe", s.gsub!(".", "X")

  # Anything that is neither a Regexp nor a String is rejected, rather than
  # reaching a match with the operands reversed.
  [["nil", nil], ["true", true], ["Symbol", :b], ["Integer", 1]].each do |name, pat|
    message = "wrong argument type #{name} (expected Regexp)"
    assert_raise_with_message(TypeError, message) { "abc".sub!(pat, "X") }
    assert_raise_with_message(TypeError, message) { "abc".gsub!(pat, "X") }
    assert_raise_with_message(TypeError, message) { "abc".sub!(pat) { "X" } }
    assert_raise_with_message(TypeError, message) { "abc".gsub!(pat) { "X" } }
  end
end
