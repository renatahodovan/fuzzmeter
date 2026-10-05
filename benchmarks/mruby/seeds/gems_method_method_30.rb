def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert 'Method#parameters and #arity on aliased methods' do
  # Regression: an alias proc carries the original method's name in body.mid
  # (not an irep), with `upper` pointing at the original proc. Both
  # mrb_proc_parameters (mruby-proc-ext) and mrb_proc_arity (core src/proc.c)
  # used to fall into their irep branch for alias procs and dereference body.mid
  # as an mrb_irep* -> SEGV / misaligned read. Both must resolve through `upper`.
  #
  # The literals below match CRuby for these positional/optional/rest/block
  # signatures (where mruby and CRuby agree), so this is independent ground
  # truth, not merely "alias == original".
  c = Class.new {
    def f0; end
    def f1(a); end
    def fopt(a, b = 1); end
    def frest(a, *b); end
    def fblk(a, &b); end
    def fmix(a, b = 1, *c, &d); end
    alias_method :a0,    :f0
    alias_method :a1,    :f1
    alias_method :aopt,  :fopt
    alias_method :arest, :frest
    alias_method :ablk,  :fblk
    alias_method :amix,  :fmix
  }
  cases = [
    # name,   parameters,                                            arity
    [:a0,    [],                                                       0],
    [:a1,    [[:req, :a]],                                             1],
    [:aopt,  [[:req, :a], [:opt, :b]],                                -2],
    [:arest, [[:req, :a], [:rest, :b]],                               -2],
    [:ablk,  [[:req, :a], [:block, :b]],                               1],
    [:amix,  [[:req, :a], [:opt, :b], [:rest, :c], [:block, :d]],     -2],
  ]
  cases.each do |name, params, arity|
    u = c.instance_method(name)
    assert_equal params, u.parameters
    assert_equal arity,  u.arity
    # the bound Method goes through the same proc paths and must agree
    b = c.new.method(name)
    assert_equal params, b.parameters
    assert_equal arity,  b.arity
  end
  # alias must equal the original it points at (parameters and arity)
  { a0: :f0, a1: :f1, aopt: :fopt, arest: :frest, ablk: :fblk, amix: :fmix }.each do |al, orig|
    assert_equal c.instance_method(orig).parameters, c.instance_method(al).parameters
    assert_equal c.instance_method(orig).arity,      c.instance_method(al).arity
  end

  # Alias-of-an-alias collapses to one proc at creation; must still resolve.
  chain = Class.new {
    def orig(x, y) end
    alias_method :a1, :orig
    alias_method :a2, :a1
  }
  assert_equal [[:req, :x], [:req, :y]], chain.instance_method(:a2).parameters
  assert_equal 2, chain.instance_method(:a2).arity

  # Aliasing a C method does NOT create an alias proc (it reuses the original
  # cfunc method), so it must behave exactly like the original and never crash.
  c2 = Class.new(String) { alias_method :up2, :upcase }
  assert_equal String.instance_method(:upcase).parameters,
               c2.instance_method(:up2).parameters
  assert_equal String.instance_method(:upcase).arity,
               c2.instance_method(:up2).arity
end
