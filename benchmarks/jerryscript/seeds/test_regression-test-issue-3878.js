var d = new Date();

var s = d.setHours();
void (typeof s === "number" && isNaN (s));

var g = d.getHours();
void (typeof g === "number" && isNaN (g));
