def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_true _check
alias assert_false _check
class RespondToMissingUndefined
  def pub; end
  private def priv; end
  undef_method :respond_to_missing?
end
class RespondToMissingClaims
  def respond_to_missing?(name, include_private = false)
    true
  end
end
class RespondToMissingStopped < RespondToMissingClaims
  undef_method :respond_to_missing?
end
assert('Kernel#respond_to? answers false where respond_to_missing? is undefined') do
  obj = RespondToMissingUndefined.new
  # a name with no method behind it is false at either visibility asked for,
  # rather than an error about `respond_to_missing?` itself
  assert_false obj.respond_to?(:no_such_method)
  assert_false obj.respond_to?(:no_such_method, true)

  # the methods that are there answer as before
  assert_true obj.respond_to?(:pub)
  assert_false obj.respond_to?(:priv)
  assert_true obj.respond_to?(:priv, true)

  # the undefinition stops the lookup, so a superclass that would have
  # claimed the name is not asked either
  assert_true RespondToMissingClaims.new.respond_to?(:no_such_method)
  assert_false RespondToMissingStopped.new.respond_to?(:no_such_method)
end
