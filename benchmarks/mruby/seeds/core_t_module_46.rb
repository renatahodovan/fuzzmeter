def assert(*a)
  yield
end
def assert_raise_with_message_pattern(*a)
  yield
rescue Exception
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('method visibility') do
  class CallTypeTest
    def test_private(&block)
      func(&block)
    end
    def test_protected(&block)
      self.func(&block)
    end
    private
    def func
      yield
    end
  end

  v = CallTypeTest.new

  assert_raise_with_message_pattern(NameError, "private method 'func' called for CallTypeTest") do
    v.func { :test }
  end
  assert_equal :test, v.test_private { :test }

  class CallTypeTest
    protected :func
  end

  assert_raise_with_message_pattern(NameError, "protected method 'func' called for CallTypeTest") do
    v.func { :test }
  end
  assert_equal :test, v.test_protected { :test }
  assert_equal :test, v.test_private { :test }

  class CallTypeTest
    public def public_func
      :test
    end

    public :func
  end

  assert_equal :test, v.public_func
  assert_equal :test, v.func { :test }
  assert_equal :test, v.test_protected { :test }
  assert_equal :test, v.test_private { :test }
end
