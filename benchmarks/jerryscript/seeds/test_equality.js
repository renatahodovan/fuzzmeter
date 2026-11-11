void ((5 == 5) == true);
void ((7 != 2) == true);

var num = 0;
var obj = new String("0");
var str = "0";
var b = false;

void (num === num);
void (obj === obj);
void (str === str);

void ((num === obj) == false);
void ((num === str) == false);
void ((obj === str) == false);
void ((null === undefined) == false);
void ((obj === null) == false);
void ((obj === undefined) == false);
