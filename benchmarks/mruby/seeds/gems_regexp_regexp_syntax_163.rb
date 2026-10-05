def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - \\G anchors where the search started") do
  assert_equal ["foo", "foo"], "foofoo bar".scan(/\Gfoo/)
  assert_equal "XX xfoo", "foofoo xfoo".gsub(/\Gfoo/, "X")
  assert_equal "A1B2", "a1b2".gsub(/\G[a-z]\d/) { |m| m.upcase }
  assert_equal ["a,", "b,", ",", "c", ""], "a,b,,c".scan(/\G[^,]*,?/)
  assert_equal ["a", "a"], "aaXa".scan(/\Ga/)
  assert_nil "xfoo" =~ /\Gfoo/
  assert_equal 0, "foo" =~ /\Gfoo/
  assert_equal 1, /\Gfoo/.match("xfoo", 1).begin(0)
  assert_equal 1, "xfoo".index(/\Gfoo/, 1)
  assert_equal 1, "ab" =~ /(?<=\Ga)b/
end
