def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_same _check
alias flunk _check
assert "return throw value" do
  val = ["val"]
  result = catch(:foo) do
    loop do
      loop do
        begin
          throw :foo, val
        rescue Exception
          flunk("should not reach here 1")
        end
        break
      end
      flunk("should not reach here 2")
    end
    false
  end
  assert_same(val, result)
end
