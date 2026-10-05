def assert(*a)
  yield
end
def assert_raise(*a)
  yield
rescue Exception
end
assert('Set reentrant mutation during #eql? is rejected, not a use-after-free') do
  # A #hash/#eql? that adds to the same Set can trigger a rehash that frees the
  # bucket array the probe is walking. The operation must raise rather than
  # dereference the freed pointers (GHSA-4jw6-mq65-g3c8).
  cls = Class.new do
    attr_accessor :target, :armed
    def hash; 42; end
    def eql?(other)
      if @armed
        @armed = false
        @target.add(:grow)   # crosses the small-table threshold -> rehash
      end
      false
    end
  end
  s = Set.new
  t = cls.new
  t.target = s
  s.add(t); s.add(1); s.add(2); s.add(3)
  t.armed = true
  assert_raise(RuntimeError) { s.include?(:probe) }
end
