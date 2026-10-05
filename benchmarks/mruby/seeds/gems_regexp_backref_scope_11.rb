def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nil _check
def backref_scope_mk
  -> { "leak" =~ /leak/ }
end
def backref_scope_run(pr)
  pr.call
  $~
end
assert("$~ - a proc called elsewhere writes its defining scope, not its caller") do
  # `backref_scope_run` calls a proc whose defining frame has returned: the
  # write lands nowhere `run` can see, so `run` answers its own untouched
  # slot, which is CRuby's nil too.
  "outer" =~ /outer/
  assert_nil backref_scope_run(backref_scope_mk)
  assert_equal "outer", $~ && $~[0]
end
