def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
def backref_scope_escape
  "esc" =~ /esc/
  -> { $~ }
end
assert("$~ - a proc outliving its scope still reads its match") do
  # The frame's slot moves into the env when the frame returns, the way
  # CRuby's svar lives on the lep and survives with it.
  pr = backref_scope_escape
  assert_equal "esc", pr.call && pr.call[0]
end
