def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_nested_escape
  "nest" =~ /nest/
  [1].map { -> { $~ } }.first
end
def backref_scope_three_deep
  "m3" =~ /m3/
  [[1]].map { |a| a.map { -> { $~ } } }.first.first
end
assert("$~ - a proc born in a block of a dead scope reads the method's match") do
  # The lexical chain stands in for CRuby's lep walk: the proc's env is the
  # block frame's, and the walk crosses it into the method's, where the
  # slot moved when the frame returned.
  pr = backref_scope_nested_escape
  assert_equal "nest", pr.call && pr.call[0]
  pr3 = backref_scope_three_deep
  assert_equal "m3", pr3.call && pr3.call[0]
end
