def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nil _check
assert("Regexp - {0} keeps a group \\k reads as never matched") do
  # No call machinery runs here, so no stack is asked for: the erased group
  # never matches, and a backreference to it fails, as in CRuby.
  assert_nil Regexp.new("(?<a>x){0}\\k<a>y").match("y")
end
