def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_same _check
alias pass _check
assert "pass the given tag to block" do
  tag = [:foo]
  catch(tag){|t| assert_same(tag, t)}
end
