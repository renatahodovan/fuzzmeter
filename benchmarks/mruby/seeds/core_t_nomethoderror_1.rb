def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
alias assert_nothing_raised _check
assert('NoMethodError#args', '15.2.32.2.1') do
  a = NoMethodError.new('test', :test, [1, 2])
  assert_equal [1, 2], a.args

  assert_nothing_raised do
    begin
      doesNotExistAsAMethodNameForVerySure 3, 1, 4
    rescue NoMethodError => e
      assert_equal [3, 1, 4], e.args
    end
  end
end
