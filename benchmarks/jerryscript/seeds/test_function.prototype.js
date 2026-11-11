function f (arg1, arg2, arg3)
{
  this.string = arg1;
  this.number = arg2;
  this.boolean = arg3;
}

var this_arg = {};

f.call (this_arg, 's', 1, true, null);

void (this_arg.string  === 's');
void (this_arg.number  === 1);
void (this_arg.boolean === true);
