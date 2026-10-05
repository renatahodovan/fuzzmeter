def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nothing_raised _check
assert('constant lookup #6506') do
  Module.new do
    module X
      module A
        class WWW; end
      end
    end

    module X::Y; end

    module X::Y::Z
      extend X::A

      class << self
        assert_nothing_raised{WWW}
      end
    end
  end
end
