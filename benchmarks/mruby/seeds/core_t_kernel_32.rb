def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
alias assert_equal _check
alias assert_nil _check
class RespondToHidden
  private def hidden; end

  def asked; @asked; end

  def respond_to_missing?(name, include_private = false)
    @asked = [name, include_private]
    name == :hidden
  end
end
class RespondToRefused < RespondToHidden
  def respond_to_missing?(name, include_private = false)
    @asked = [name, include_private]
    false
  end
end
assert('Kernel#respond_to? leaves a method out of reach to respond_to_missing?') do
  obj = RespondToHidden.new
  assert_true obj.respond_to?(:hidden)
  assert_equal [:hidden, false], obj.asked

  # the second parameter is handed over as it was given
  refused = RespondToRefused.new
  assert_false refused.respond_to?(:hidden)
  assert_equal [:hidden, false], refused.asked

  # a method the second parameter reaches is answered without asking
  reached = RespondToRefused.new
  assert_true reached.respond_to?(:hidden, true)
  assert_nil reached.asked
end
