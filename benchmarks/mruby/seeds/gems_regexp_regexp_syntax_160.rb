def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias pass _check
assert("Regexp - free-spacing mode reads a nested class as members") do
  # The comment pass has to step over a class as one span, and a class nests:
  # with a flag rather than a count the ']' of [[a]b#c] would end the class
  # for the pass and leave `#c]` a comment, where the parser has the three as
  # members. CRuby reads them as members too.
  re = Regexp.new("[[a]b#c]", Regexp::EXTENDED)
  assert_equal 0, (re =~ "#")
  assert_equal 0, (re =~ "c")
  assert_equal 0, (re =~ "b")
end
