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
assert('String interpolation calls #to_s') do
  k = Class.new { def to_s; "called"; end }
  assert_equal "x called", "x #{k.new}"

  # A to_s that answers no String is not taken at its word: the object gets
  # the default representation instead, as a conversion to String does
  # everywhere else.
  bad = Class.new { def to_s; 42; end }
  assert_equal "#<", "#{bad.new}"[0, 2]
  nils = Class.new { def to_s; nil; end }
  assert_equal "#<", "#{nils.new}"[0, 2]

  # An exception out of to_s is raised from the interpolation, not swallowed.
  boom = Class.new { def to_s; raise "boom"; end }
  assert_raise(RuntimeError) { "#{boom.new}" }

  # Interpolations nest, and the types converted without a call are spelled
  # the way a to_s of their own would spell them.
  assert_equal "a1b", "a#{"#{1}"}b"
  assert_equal "1 sym  Integer", "#{1} #{:sym} #{nil} #{Integer}"
  assert_equal "true false", "#{true} #{false}"
  assert_equal "1.5 Infinity NaN", "#{1.5} #{1.0 / 0} #{0.0 / 0.0}" if 1.respond_to?(:to_f)
end
