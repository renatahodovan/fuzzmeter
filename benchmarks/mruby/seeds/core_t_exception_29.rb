def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nothing_raised _check
assert('Exception#backtrace') do
  assert_nothing_raised do
    begin
      raise "get backtrace"
    rescue => e
      e.backtrace
    end
  end
end
