var arrayBindNoArgs = Array.bind (this);
var bindWithArgs = arrayBindNoArgs.bind (this, 1, 2);
var array = new bindWithArgs ();
void (array instanceof Array);
void (array[0] === 1);
void (array[1] === 2);
