for (var i = 0; i < 1000; i++)
{
  switch (1)
  {
  default:
    /* This block must not be enclosed in braces. */
    let j = eval();
    continue;
  }
}

next:
for (var i = 0; i < 1000; i++)
{
  for (let j = eval(); true; )
  {
    continue next;
  }
}

next:
for (var i = 0; i < 1000; i++)
{
  for (let j in {a:1})
  {
    eval()
    continue next;
  }
}
