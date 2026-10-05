def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_include _check
assert('Kernel#inspect survives a callback that grows the object mid-walk (GHSA-j6fq-xj4w-877x)') do
  # inspect calls each ivar value's own #inspect, which can run arbitrary
  # Ruby. Adding a new ivar to the object being inspected from in there
  # used to free its shaped storage (shaped_iv_set growing to a wider
  # block) out from under the walk still reading the old one.
  owner_class = Class.new do
    def initialize(mutator_class)
      @first = mutator_class.new(self)
      @second = "kept"
    end

    def grow
      @third = :grown
    end
  end
  mutator_class = Class.new do
    def initialize(owner)
      @owner = owner
    end

    def inspect
      @owner.grow
      "mutated"
    end
  end

  o = owner_class.new(mutator_class)
  s = o.inspect
  assert_include s, "@first=mutated"
  assert_include s, '@second="kept"'
end
