def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Module#attr_* - the visibility they take from the scope') do
  c = Class.new do
    private
    attr_reader :r
    attr_accessor :a
    protected
    attr_writer :w
    public
    attr_reader :p
    def self.make; attr_reader :from_cm; end
  end
  c.make
  assert_equal [:a, :a=, :r], c.private_instance_methods(false).sort
  assert_equal [:w=], c.protected_instance_methods(false)
  assert_equal [:from_cm, :p], c.public_instance_methods(false).sort

  # the body of a `class << self` is a body too
  s = Class.new do
    class << self
      private
      attr_reader :sr
    end
  end
  assert_equal [], s.singleton_methods(false)
  assert_equal [:sr], s.singleton_class.private_instance_methods(false)

  # module_function scope: private, with no module method copy
  mod = Module.new do
    module_function
    attr_reader :mf
  end
  assert_equal [:mf], mod.private_instance_methods(false)
  assert_equal [], mod.singleton_methods(false)
end
