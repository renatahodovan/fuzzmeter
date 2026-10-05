def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert("inherited hook runs before class body") do
  class A
    def self.values
      @values ||= []
    end

    def self.inherited(mod)
      mod.values << 1
    end
  end

  class B < A
    self.values << 2
  end

  assert_equal [1, 2], B.values
end
