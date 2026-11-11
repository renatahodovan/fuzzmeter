var name = "";

try
{
    Promise.race([""]).$()
}
catch (e)
{
    name = e.name;
}

void (name === "TypeError");
