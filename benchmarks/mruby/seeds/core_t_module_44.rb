def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_kind_of _check
assert('Issue 1467') do
  module M1
    def initialize
      super()
    end
  end

  class C1
    include M1
      def initialize
        super()
      end
  end

  class C2
    include M1
  end

  assert_kind_of(M1, C1.new)
  assert_kind_of(M1, C2.new)
end
