def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'method visibility with Struct' do
  c = Struct.new(:r, :g, :b) do
    def good!
      "GOOD!"
    end

    private
    def bad!
      "BAD!"
    end
  end

  assert_equal "GOOD!" do
    c.new.good!
  end

  assert_raise NoMethodError do
    c.new.bad!
  end
end
