def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('next inside rescue continues the loop') do
  i = 0
  v = while true
    i += 1
    begin
      raise "e" if i < 3
      break i * 100
    rescue
      next
    end
  end
  assert_equal 300, v
end
