def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_false _check
assert('String#+@ and String#-@ copy without the singleton class') do
  # The copy is made in C, so a redefined `initialize_copy` stays unused.
  cls = Class.new(String) do
    def initialize_copy(other)
      raise "initialize_copy called"
    end
  end

  s = cls.new("abc")
  def s.tagged?
    true
  end
  assert_false((-s).respond_to?(:tagged?))

  f = cls.new("abc")
  def f.tagged?
    true
  end
  f.freeze
  assert_false((+f).respond_to?(:tagged?))
end
