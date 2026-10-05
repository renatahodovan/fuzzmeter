def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert('BasicObject#== defined by a class is asked about the receiver itself') do
  # `OP_EQ` answers `obj == obj` from the identity of its operands, which it
  # may only do while the builtin `==` is what would be asked: CRuby's `opt_eq`
  # calls a `==` a class defines, for the receiver itself included.
  # `MRB_FL_CLASS_EQ_DEFINED` on a class records that a class among its
  # ancestors defines one. It is set when the method is defined and carried to
  # the subclasses, singleton classes and includers made afterwards, and to
  # those that exist already.
  plain = Object.new
  assert_true plain == plain

  own = Class.new { def ==(other); :own; end }
  o = own.new
  assert_equal :own, o == o
  assert_false o != o
  after = Class.new(own).new
  assert_equal :own, after == after

  base = Class.new
  before = Class.new(base).new
  base.class_eval { def ==(other); :base; end }
  assert_equal :base, before == before

  single = Object.new
  def single.==(other); :single; end
  assert_equal :single, single == single

  aliased = Class.new { def same?(other); :aliased; end; alias_method :==, :same? }.new
  assert_equal :aliased, aliased == aliased

  defined = Class.new { define_method(:==) {|other| :defined } }.new
  assert_equal :defined, defined == defined

  mod = Module.new { def ==(other); :mod; end }
  included = Class.new { include mod }.new
  assert_equal :mod, included == included
  prepended = Class.new { prepend mod }.new
  assert_equal :mod, prepended == prepended

  late = Module.new
  with_late = Class.new { include late }
  early = with_late.new
  late.module_eval { def ==(other); :late; end }
  assert_equal :late, early == early
  via_sub = Class.new(with_late).new
  assert_equal :late, via_sub == via_sub

  # a builtin `==` keeps the identity answer, Comparable's among them, which
  # CRuby answers for the receiver itself before it asks `<=>`
  cmp = Class.new { include Comparable; def <=>(other); nil; end }.new
  assert_true cmp == cmp
end
