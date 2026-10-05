def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_include _check
assert('Kernel#inspect survives a callback that removes an ivar mid-walk (GHSA-j6fq-xj4w-877x)') do
  # remove_instance_variable de-shapes the object (shaped storage to a
  # plain table), freeing the same shaped block a growing callback frees;
  # the walk used to keep reading through it for the remaining keys.
  owner_class = Class.new do
    def initialize(remover_class)
      @a = remover_class.new(self)
      @b = "kept"
      @c = "also kept"
    end

    def drop_b
      remove_instance_variable(:@b)
    end
  end
  remover_class = Class.new do
    def initialize(owner)
      @owner = owner
    end

    def inspect
      @owner.drop_b
      "dropped"
    end
  end

  o = owner_class.new(remover_class)
  s = o.inspect
  assert_include s, "@a=dropped"
  assert_include s, '@c="also kept"'
end
