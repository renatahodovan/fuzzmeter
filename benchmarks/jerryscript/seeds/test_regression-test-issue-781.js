try
{
  Function (Array.isArray);
  void (false);
}
catch (e)
{ 
  void (e instanceof SyntaxError);
}

try { Function(TypeError.prototype) } catch (err) { }
