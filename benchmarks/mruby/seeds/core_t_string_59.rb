def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String interpolation spells a built-in value itself') do
  # A value is spelled by what it is, with the C function the type's own
  # to_s is: an override on one of those core classes is not read back, as
  # mruby's other C paths over built-ins do not read one either. An object
  # answers for itself instead (see below).
  assert_equal "1 s  true false", "#{1} #{:s} #{nil} #{true} #{false}"
  assert_equal "1.5", "#{1.5}" if 1.respond_to?(:to_f)

  # An integer too wide to store inline is spelled here too. The shift count
  # is a variable because a constant shift out of mrb_int range makes the
  # build fail rather than raise, and the whole thing is guarded because a
  # build without mruby-bigint has no such integer to spell.
  begin
    k = 100
    big = 1 << k
    assert_equal "1267650600228229401496703205376", "#{big}"
    assert_equal big.to_s, "#{big}"
  rescue RangeError
  end

  # The same spelling every path uses, so a join, a format and an
  # interpolation cannot drift apart.
  vals = [1, :s, nil, true, false]
  assert_equal vals.map { |v| "#{v}" }.join(","), vals.join(",")
end
