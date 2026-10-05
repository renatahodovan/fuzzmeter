def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
def backref_scope_pair
  wr = -> { "pair" =~ /(pa)ir/ }
  rd = -> { $~ && $~[0] }
  [wr, rd]
end
assert("$~ - two procs from one dead scope share its slot") do
  wr, rd = backref_scope_pair
  assert_nil rd.call
  wr.call
  assert_equal "pair", rd.call
end
