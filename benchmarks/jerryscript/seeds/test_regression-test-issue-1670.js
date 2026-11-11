var name = "";

try
{
  Int16Array.from();
}
catch (e)
{
  name = e.name;
}

void (name === "TypeError");

Int16Array.of();
