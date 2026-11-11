var a = JSON.stringify (b=+'�');

void (a === "null");

var b = JSON.stringify (b=-'�0001');

void (b === "null");

var c = JSON.stringify (b=+'�');

void (c === "null");
