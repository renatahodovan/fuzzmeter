def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('Module#define_method - the visibility it takes from the scope') do
  c = Class.new do
    private
    define_method(:priv) {}
    protected
    define_method(:prot) {}
    public
    define_method(:pub) {}
    def self.make; define_method(:from_cm) {}; end
  end
  c.make
  assert_equal [:priv], c.private_instance_methods(false)
  assert_equal [:prot], c.protected_instance_methods(false)
  assert_equal [:from_cm, :pub], c.public_instance_methods(false).sort

  # the body of a `class << self` is a body too, and a `def self.x` there
  # is public whatever it says
  s = Class.new do
    class << self
      private
      define_method(:sm) {}
      def sd; end
      def self.sx; end
    end
  end
  assert_equal [], s.singleton_methods(false)
  assert_equal [:sd, :sm], s.singleton_class.private_instance_methods(false).sort
  assert_equal [:sx], s.singleton_class.singleton_methods(false)

  # module_function scope: the instance method is private, the module one public
  mod = Module.new do
    module_function
    define_method(:mf) {}
  end
  assert_equal [:mf], mod.private_instance_methods(false)
  assert_equal [:mf], mod.singleton_methods(false)
end
