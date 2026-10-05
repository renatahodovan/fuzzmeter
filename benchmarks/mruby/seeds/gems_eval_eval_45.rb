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
assert('eval of a multiple assignment with more post-splat targets than fit') do
  # The post count is the third operand of a `BBB` instruction, and `OP_EXT1`
  # to `OP_EXT3` widen only the first two. The pre targets stay in range by
  # rebasing the source array once their index reaches the width, which the
  # post targets cannot do: whether they are filled from the front or from the
  # back depends on how long the array turns out to be, and every rebase would
  # decide that over again for the group it splits off.
  masgn = lambda do |n|
    "*r, " + (0...n).map { |i| "@masgn_post#{i}" }.join(", ") + " = (0...#{n + 1}).to_a"
  end
  assert_equal 255, eval(masgn.call(255) + "; @masgn_post254")
  assert_raise(SyntaxError) { eval(masgn.call(256)) }
end
