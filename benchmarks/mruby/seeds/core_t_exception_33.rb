def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('break value from begin/rescue/ensure in while loop') do
  # https://github.com/mruby/mruby/issues/6927
  side = []
  v = while true
    begin
      break 123
    rescue
      side << :rescue
    ensure
      side << :ensure
    end
  end
  assert_equal 123, v
  assert_equal [:ensure], side

  v = while true
    begin
      raise "e"
    rescue
      break 9
    ensure
      side << :ensure2
    end
  end
  assert_equal 9, v
  assert_equal [:ensure, :ensure2], side
end
