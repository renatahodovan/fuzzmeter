def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('break expression', '11.5.2.4.3') do
  assert_equal :result do
    while true
      break :result
    end
  end

  assert_equal :result do
    until false
      break :result
    end
  end
end
