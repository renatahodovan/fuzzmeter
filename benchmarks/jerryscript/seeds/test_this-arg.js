var i = 0;

function a() {}

a.prototype.b = function() { i++; }

a.prototype.c = function() { this.b(); i++; }

var aa = new a();
aa.c();

void (i === 2);
