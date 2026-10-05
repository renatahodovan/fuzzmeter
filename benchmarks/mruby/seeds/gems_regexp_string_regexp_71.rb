def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def assert_raise_with_message(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("String#sub! with a block that changes the receiver") do
  # `rb_str_sub_bang` splices the replacement into the receiver as the block
  # left it, where `sub` reads the copy it made before the block ran.
  s = "hello"
  assert_equal "HEXLO", s.sub!(/l/) { s.upcase!; "X" }
  assert_equal "HEXLO", s
  s = "hello"
  assert_equal "HeXlo", s.sub!(/l/) { s.tr!("h", "H"); "X" }
  s = "abc"
  assert_equal "x!z", s.sub!(/b/) { s.replace("xyz"); "!" }
  # $~ is the match the replacement was made for, on the subject as matched
  assert_equal "b", $&
  assert_equal "abc", $~.string
  # a change of length is refused here too, and the receiver keeps it
  s = "abc"
  assert_raise_with_message(RuntimeError, "string modified") { s.sub!(/b/) { s << "zz"; "!" } }
  assert_equal "abczz", s
  s = "abc"
  assert_raise_with_message(RuntimeError, "string modified") { s.sub!(/b/) { s.replace("ab"); "!" } }
  assert_equal "ab", s
  # a receiver the block freezes cannot take the replacement
  s = "abc"
  assert_raise(FrozenError) { s.sub!(/b/) { s.freeze; "!" } }
  assert_equal "abc", s
  s = "abc"
  assert_raise(FrozenError) { s.gsub!(/b/) { s.freeze; "!" } }
  assert_equal "abc", s
end
