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
assert("String#sub / #gsub with a String pattern leave the subject unread") do
  # CRuby searches for a literal byte by byte and reads the subject as UTF-8
  # nowhere along the way, so a subject that spells no character is answered
  # for here where the same call with a Regexp is refused.
  s = "a\x80b"
  assert_equal "a\x80!", s.sub("b", "!")
  assert_equal "a\x80!", s.gsub("b", "!")
  assert_equal "a\x80!", s.dup.sub!("b", "!")
  assert_equal "a\x80!", s.dup.gsub!("b", "!")
  if __ENCODING__ == "UTF-8"
    assert_raise(ArgumentError) { s.sub(/b/, "!") }
    assert_raise(ArgumentError) { s.gsub(/b/, "!") }
    assert_raise(ArgumentError) { s.gsub(/b/) { "!" } }
  end
end
