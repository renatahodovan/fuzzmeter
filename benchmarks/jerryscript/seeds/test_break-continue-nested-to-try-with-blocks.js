/* with */

for (var i = 0; i < 10; i++)
{
  with ({})
  {
    break;

    void (false);
  }
}
void (i === 0);

for (var i = 0; i < 10; i++)
{
  with ({})
  {
    continue;

    void (false);
  }
}
void (i === 10);

/* try */
for (var i = 0; i < 10; i++)
{
  try
  {
    break;

    void (false);
  }
  catch (e)
  {
  }
}
void (i === 0);

for (var i = 0; i < 10; i++)
{
  try
  {
    continue;

    void (false);
  }
  catch (e)
  {
  }
}
void (i === 10);

/* catch */
for (var i = 0; i < 10; i++)
{
  try
  {
    throw new TypeError ();
    void (false);
  }
  catch (e)
  {
    break;
    void (false);
  }
}
void (i === 0);

for (var i = 0; i < 10; i++)
{
  try
  {
    throw new TypeError ();
    void (false);
  }
  catch (e)
  {
    continue;
    void (false);
  }
}
void (i === 10);


/* finally */
for (var i = 0; i < 10; i++)
{
  try
  {
    throw new TypeError ();
    void (false);
  }
  catch (e)
  {
  }
  finally
  {
    break;
    void (false);
  }
}
void (i === 0);

for (var i = 0; i < 10; i++)
{
  try
  {
    throw new TypeError ();
    void (false);
  }
  catch (e)
  {
  }
  finally
  {
    continue;
    void (false);
  }
}
void (i === 10);


/* with - switch */

str = '';
for (var i = 0; i < 10; i++)
{
  with ({})
  {
    switch (i)
    {
      case 0:
        str += 'A';
        break;
      default:
        str += 'B';
        continue;
    }

    str += 'C';
  }
}
void (str === 'ACBBBBBBBBB');
