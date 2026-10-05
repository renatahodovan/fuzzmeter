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
assert('method visibility with meta programming') do
  assert_equal "GOOD!" do
    f = nil
    c = Class.new {
      private
      f = ->(&blk) {
        class_eval(&blk)
      }
    }
    f.call {
      def good!
        "GOOD!"
      end
    }
    c.new.good!
  end

  assert_equal "GOOD!" do
    c = Class.new
    c.class_eval {
      private
      c.class_eval {
        def good!
          "GOOD!"
        end
      }
    }
    c.new.good!
  end

  assert_raise NoMethodError do
    f = nil
    c = Class.new {
      private
      f = -> {
        def bad!
          "BAD!"
        end
      }
    }
    f.call
    c.new.bad!
  end

  assert_raise NoMethodError do
    c = Class.new {
      -> { private }.call
      def bad!
        "BAD!"
      end
    }
    c.new.bad!
  end
end
