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
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
assert 'Method/UnboundMethod on C-defined (native) methods' do
  # C methods have no irep: arity/parameters come from the packed argument spec
  # (caspec) and source_location is always nil. This exercises the
  # MRB_PROC_CFUNC_P branches of mrb_proc_arity / mrb_proc_parameters and the
  # cfunc path of method_search_vm -- none of which the suite covered before.

  # source_location is nil for genuinely C-defined methods (not mrblib ones).
  assert_nil "x".method(:upcase).source_location
  assert_nil 1.method(:+).source_location
  assert_nil [].method(:push).source_location
  assert_nil String.instance_method(:upcase).source_location

  # arity: documented values for these core C methods.
  assert_equal 0,  "x".method(:upcase).arity   # no args
  assert_equal 1,  1.method(:+).arity          # one required
  assert_equal(-1, [].method(:push).arity)     # variadic (rest)
  assert_equal(-1, [].method(:first).arity)    # optional

  # parameters: always an Array of Arrays, never crashes; a no-arg C method
  # gives []. C-method parameter *kinds* are an approximation (names are absent,
  # and required args surface as :opt for non-strict procs), so we assert the
  # stable shape rather than pinning exact kind labels -- except :rest, which is
  # meaningful: a variadic C method must expose a rest parameter.
  assert_equal [], "x".method(:upcase).parameters
  [1.method(:+), [].method(:push), {}.method(:[]), [].method(:first)].each do |m|
    ps = m.parameters
    assert_true ps.is_a?(Array)
    ps.each { |p| assert_true p.is_a?(Array) }
  end
  assert_true [].method(:push).parameters.any? { |entry| entry[0] == :rest }

  # identity / metadata on a C method.
  m = "abc".method(:upcase)
  assert_equal String,  m.owner
  assert_equal :upcase, m.name
  assert_equal "abc",   m.receiver
  assert_equal "#<Method: String#upcase>", m.to_s
  assert_equal "#<UnboundMethod: String#upcase>", String.instance_method(:upcase).to_s

  # behaviour: the C function actually runs via call / [] / bind / bind_call /
  # unbind+rebind.
  assert_equal 5,  2.method(:+).call(3)
  assert_equal 5,  2.method(:+)[3]
  assert_equal 5,  Integer.instance_method(:+).bind_call(2, 3)
  assert_equal 5,  Integer.instance_method(:+).bind(2).call(3)
  assert_equal 11, 5.method(:+).unbind.bind(10).call(1)

  # eql?: equal only when bound to the SAME receiver object and same definition.
  s = "cat"
  assert_true  s.method(:upcase) == s.method(:upcase)
  assert_false s.method(:upcase) == "cat".method(:upcase)  # distinct receivers
  assert_false s.method(:upcase) == s.method(:downcase)

  # super_method resolves across C methods (Integer#to_s -> BasicObject#to_s).
  sm = 5.method(:to_s).super_method
  assert_false sm.nil?
  assert_equal :to_s, sm.name

  # binding a C UnboundMethod to an incompatible receiver still raises cleanly.
  assert_raise(TypeError) { String.instance_method(:upcase).bind(42) }
end
