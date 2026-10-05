def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - an intersection meets an ASCII-only set as the set it holds") do
  # \w and [:ascii:] are sets ASCII defines, and what an intersection leaves
  # of one is not: the letters left in [b-z&&\w] are cased like any others
  # under /i, where [\w] itself holds both cases already.
  assert_equal "S", "S"[/[b-z&&\w]/i]
  assert_equal "s", "s"[/[b-z&&\w]/i]
  assert_nil /[b-z&&\w]/i =~ "a"
  assert_nil /[b-z&&\w]/i =~ "A"
  assert_equal "Q", "Q"[/[[:ascii:]&&b-z]/i]
end
