/* argument is not reference */
void (delete 0 === true);
void (delete "0" === true);
void (delete (a = 1) === true);
void (delete delete a === true);

/* argument is unresolvable reference */
void (delete undefined_variable === true);

/* argument is object-based reference */
var a = [1];
void (a[0] === 1);
void (delete a[0] === true);
void (a[0] == undefined);

var b = {c:0};
void (b.c === 0);
void (delete b.c === true);
void (b.c === undefined);

/* argument is lexical environment-based reference */
var a = 1;
void (a === 1);
void (delete a === false);
void (a === 1);
