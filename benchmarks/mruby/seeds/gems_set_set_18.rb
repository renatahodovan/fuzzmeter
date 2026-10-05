def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_same _check
alias assert_nothing_raised _check
assert("Set#each") do
  ary = [1,3,5,7,10,20]
  set = Set.new(ary)

  ret = set.each { |o| }
  assert_true set.equal?(ret) # assert_same

  e = set.each
  assert_true e.instance_of?(Enumerator)

  assert_nothing_raised {
    set.each { |o|
      ary.delete(o) or raise "unexpected element: #{o}"
    }
    ary.empty? or raise "forgotten elements: #{ary.join(', ')}"
  }
end
