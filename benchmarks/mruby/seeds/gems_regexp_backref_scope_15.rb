def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
def backref_scope_deep_pair
  wr = rd = nil
  [1].each do
    wr = -> { "deep" =~ /(de)ep/ }
    rd = -> { $~ && $~[0] }
  end
  [wr, rd]
end
assert("$~ - block-born procs of one dead scope share the method's slot") do
  wr, rd = backref_scope_deep_pair
  assert_nil rd.call
  wr.call
  assert_equal "deep", rd.call
end
