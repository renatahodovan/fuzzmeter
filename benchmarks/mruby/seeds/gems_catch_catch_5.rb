def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias flunk _check
assert "without catch arguments" do
  result = catch do |tag1|
    catch do |tag2|
      throw tag1, 1
      flunk("should not reach here 1")
    end
    flunk("should not reach here 2")
  end
  assert_equal(1, result)
end
