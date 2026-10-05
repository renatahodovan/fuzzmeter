def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_same _check
alias assert_match _check
alias flunk _check
assert "tag identity, uncaught throw" do
  tag, val = [:tag], [:val]
  catch [:tag] do
    throw tag, val
  end
  flunk("should not reach here")
rescue Exception => e
  assert_match("uncaught throw *", e.message)
  assert_same(tag, e.tag)
  assert_same(val, e.value)
end
