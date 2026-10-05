def assert(*a)
  yield
end
def _check(*a)
  yield if block_given?
end
alias assert_equal _check
assert('String#bytesplice on a shared buffer') do
  # A longer replacement grows the string and then writes from `idx1`, which
  # a string sharing the same buffer still reads, so growing has to take the
  # buffer away from it. Each string is shortened before it is shared, to
  # leave spare capacity behind: one that has none cannot be grown in place
  # anyway, so it would not tell the two behaviours apart.
  a = "a" * 100 + "z" * 100
  a.bytesplice(100, 100, "")
  a_slice = a[0, 60]
  a.bytesplice(0, 1, "1234567890")
  assert_equal "1234567890" + "a" * 99, a
  assert_equal "a" * 60, a_slice

  # The sharer is the one that grows, ending below what its parent holds.
  # Contract rather than detection: that is already the case where a growth
  # keeping the buffer would have to take a copy regardless.
  b = "b" * 100 + "y" * 100
  b.bytesplice(100, 100, "")
  b_slice = b[0, 60]
  b_slice.bytesplice(0, 1, "1234567890")
  assert_equal "1234567890" + "b" * 59, b_slice
  assert_equal "b" * 100, b

  # Splicing the empty range at the end appends, and an append writes only
  # above what the sharer reads, so it stays in the buffer.
  c = "c" * 100 + "x" * 100
  c.bytesplice(100, 100, "")
  c_slice = c[0, 60]
  c.bytesplice(c.bytesize, 0, "1234567890")
  assert_equal "c" * 100 + "1234567890", c
  assert_equal "c" * 60, c_slice

  # The loop that made growth at the end quadratic: the slice shares the
  # buffer again on every turn, and the append past it stays in place.
  d = ""
  50.times { d.bytesplice(d.bytesize, 0, "0123456789012345678901234567890123456789"); d[0, 30] }
  assert_equal 2000, d.bytesize
  assert_equal "0123456789012345678901234567890123456789", d.byteslice(-40, 40)
end
