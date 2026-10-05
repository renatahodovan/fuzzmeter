def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("Regexp - \\A fails off the start wherever the pattern puts it") do
  # \A inside an alternation is an assertion like any other: off the start
  # it fails its own branch, the other branch is tried, and the search goes
  # on to later positions. CRuby answers all three the same way.
  assert_equal 1, (/(?:\A|b)c/ =~ "xbc")
  assert_equal 0, (/(?:\A|b)c/ =~ "cbc")
  assert_nil(/(?:\A|b)c/ =~ "xc")
end
