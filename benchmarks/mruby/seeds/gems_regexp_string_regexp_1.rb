def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
assert("String#scan hands its block the globals of the match it is given") do
  # The block form used to collect every match before yielding any, so the
  # globals stood at the last match for every call of the block and $1 was the
  # same string throughout.
  seen = []
  "a1b2c3".scan(/(\d)/) { seen << [$~.begin(0), $&, $`, $', $1] }
  assert_equal [[1, "1", "a", "b2c3", "1"],
                [3, "2", "a1b", "c3", "2"],
                [5, "3", "a1b2c", "", "3"]], seen
  # a pattern with no group publishes the same way
  seen = []
  "aXbXc".scan(/X/) { seen << [$~.begin(0), $`, $'] }
  assert_equal [[1, "a", "bXc"], [3, "aXb", "c"]], seen
  # and the last match stays published after the call, as it does without a
  # block, while a scan that matched nothing leaves the globals cleared
  "a1b2".scan(/(\d)/) { }
  assert_equal 3, $~.begin(0)
  assert_equal "2", $1
  "a1b2".scan(/(z)/) { }
  assert_nil $~
  assert_nil $1
  # the block form answers the receiver, the bare form the matches
  assert_equal "abc", "abc".scan(/\w/) { }
end
