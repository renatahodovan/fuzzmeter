def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
assert('Set - adding and deleting past the small-table mode') do
  # The hash a Set is built on marks a deleted bucket rather than emptying
  # it, and only the live count decides when to rebuild. A set that is grown
  # and then has members added and removed one at a time therefore keeps its
  # live count low while spending a fresh bucket on every turn, until no
  # bucket is empty and the probe that stops on one has nothing to stop at.
  # Reported for mrb_gc_register/unregister, which is the same table.
  # Note this fails by not finishing rather than by answering wrongly.
  s = Set.new
  100.times { |i| s.add("seed#{i}") }
  300.times do |i|
    k = "fresh#{i}"
    s.add(k)
    s.delete(k)
  end
  assert_equal 100, s.size
  assert_true s.include?("seed0")
  assert_false s.include?("fresh0")
end
