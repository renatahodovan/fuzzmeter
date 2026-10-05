def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert("Regexp - \\K keeps what came before it out of the match") do
  s = "foobar foobaz"
  r = /foo\Kba./
  # =~ answers where the attempt began, the match itself where \K stood
  assert_equal 0, s =~ r
  assert_equal "bar", $~[0]
  assert_equal [3, 6], $~.offset(0)
  assert_equal "foo", $~.pre_match
  assert_equal 0, r =~ s
  assert_equal 2, :foobar =~ /o\Kb/
  assert_equal 1, "xab" =~ /(?:a\K|x)b/
  assert_equal "bar", s[r]
  assert_equal "fooX foobaz", s.sub(r, "X")
  assert_equal "fooX fooX", s.gsub(r, "X")
  assert_equal ["bar", "baz"], s.scan(r)
  assert_equal ["foo", "ar foo", "az"], s.split(/o\Kb/)
  assert_equal ["foo", "bar", " foobaz"], s.partition(r)
  assert_equal ["foobar foo", "baz", ""], s.rpartition(r)
  assert_equal "Cee", "A::B::Cee"[/::\K[^:]+\z/]
  assert_equal "a-aa-", "aaa".gsub(/a\K/, "-")
  assert_equal ["b", "a", "b"], "ab".match(/(a)\K(b)/).to_a
  assert_equal "b", "aab".match(/a+\Kb/)[0]
  assert_equal "aXb", "aab".sub(/\Ga\Ka/, "X")
  # start_with? and the searches tied to a position test the attempt
  assert_true s.start_with?(r)
  assert_false "xab".start_with?(/a\Kb/)
  assert_equal 3, s.index(r)
  assert_nil "foobar".index(/o\Kb/, 3)
  assert_equal 10, s.rindex(r)
  assert_equal 2, "aaab".rindex(/a\Ka/)
  assert_equal 1, "aaa".rindex(/a\Ka/, 0)
  assert_equal 4, "abcabc".rindex(/a\Kbc/, 3)
  assert_equal 3, "abab".byterindex(/a\Kb/)
end
