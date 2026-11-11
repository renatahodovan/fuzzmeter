var obj = { "arguments": "foo" }

function testcase ()
{
  return obj.hasOwnProperty ("arguments");
}

void (testcase () === true);
