def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_nothing_raised _check
assert('BS Block [ruby-core:14395]') do
  assert_nothing_raised do
    class Controller
      def respond_to(&block)
        responder = Responder.new
        block.call(responder)
        responder.respond
      end
      def test_for_bug
        respond_to{|format|
          format.js{
            "in test"
            render{|obj|
              obj
            }
          }
        }
      end
      def render(&block)
        "in render"
      end
    end
    class Responder
      def method_missing(symbol, &block)
        "enter method_missing"
        @response = Proc.new{
          'in method missing'
          block.call
        }
        "leave method_missing"
      end
      def respond
        @response.call
      end
    end
    t = Controller.new
    t.test_for_bug
  end
end
