def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - a quantifier after a quantifier repeats the repeat") do
  # CRuby reads a second quantifier as binding the repeat before it, not the
  # atom: `a**` is `(?:a*)*`. Two spellings are not that, and are read where
  # the first quantifier is. Every repeat here is greedy, so the Pike VM
  # runs them all; the two spellings that are not a quantifier at all, the
  # non-greedy marker and the possessive one, are pinned below.
  assert_equal ["aaa"], /a**/.match("aaa").to_a
  assert_equal ["aaa"], /a+*/.match("aaa").to_a
  assert_equal ["aaa"], /a?*/.match("aaa").to_a
  assert_equal ["aaaaaa"], /a{2}{3}/.match("aaaaaa").to_a
  assert_equal ["aaaa"], /a{2}+/.match("aaaa").to_a
  assert_equal ["aaa"], /a{1,2}*/.match("aaa").to_a
  assert_equal ["aaa"], /a***/.match("aaa").to_a
  assert_equal ["aa"], /(?:a?){2}/.match("aaa").to_a
  assert_equal ["aa"], /a?{2}/.match("aaa").to_a
  assert_equal ["aa"], /(?:a?)+/.match("aa").to_a

  # `{n}` has no non-greedy form, so its `?` is a quantifier: `a{3}?` matches
  # empty where the lazy `a{3,3}?` does not. The optional wraps the copies of
  # `{n}` alone, so the rest of the pattern still has to match: `xa{2}?y`
  # takes "xy" and "xaay" but nothing between, and inside a group the capture
  # is what the wrapper let through.
  assert_equal [""], /a{3}?/.match("").to_a
  assert_equal [""], /a{3}?/.match("aa").to_a
  assert_equal ["xy"], /xa{2}?y/.match("xy").to_a
  assert_equal ["xaay"], /xa{2}?y/.match("xaay").to_a
  assert_nil /xa{2}?y/.match("xay")
  assert_equal ["xy"], /xa{1}?y/.match("xy").to_a
  assert_equal [""], /^a{2}?$/.match("").to_a
  assert_equal ["xy", ""], /x(a{2}?)y/.match("xy").to_a
  assert_equal ["xaay", "aa"], /x(a{2}?)y/.match("xaay").to_a

  # A body that matches no times matches empty however it is repeated.
  assert_equal [""], /a{0}*/.match("").to_a
  assert_equal [""], /a{0}{2}?/.match("aa").to_a

  # A repeat of a repeat is an empty-matching loop by construction; the null
  # check of both engines stops it rather than the stack limit.
  assert_equal ["aaa"], /(?:a?)**/.match("aaa").to_a
  assert_equal ["b"], /(?:a?)**b/.match("b").to_a
end
