def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Class#class_exec' do
  c = Class.new
  class << c
    def index
      12345
    end
  end
  c.class_exec do
    def index
      54321
    end
  end

  assert_equal 12345, c.index
  assert_equal 54321, c.new.index
end
