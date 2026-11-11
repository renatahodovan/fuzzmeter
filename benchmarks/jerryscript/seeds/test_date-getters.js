/* 1. test case */
var d = new Date(2015, 6, 9, 12, 13, 14, 121);

void (d.getFullYear() == 2015);
void (d.getUTCFullYear() == 2015);
void (d.getMonth() == 6);
void (d.getUTCMonth() == 6);
void (d.getDate() == 9);
void (d.getUTCDate() == 9);
void (d.getDay() == 4);
void (d.getUTCDay() == 4);
void (d.getHours() == 12);
void (d.getUTCHours() == (12 + d.getTimezoneOffset() / 60));
void (d.getMinutes() == 13);
void (d.getUTCMinutes() == 13);
void (d.getSeconds() == 14);
void (d.getUTCSeconds() == 14);
void (d.getMilliseconds() == 121);
void (d.getUTCMilliseconds() == 121);

/* 2. test case */
var d = new Date("2015-07-09T12:13:14.121+01:30");

void (d.getFullYear() == 2015);
void (d.getUTCFullYear() == 2015);
void (d.getMonth() == 6);
void (d.getUTCMonth() == 6);
void (d.getDate() == 9);
void (d.getUTCDate() == 9);
void (d.getDay() == 4);
void (d.getUTCDay() == 4);
void (d.getHours() == Math.floor(12 - 1.5 - d.getTimezoneOffset() / 60));
void (d.getUTCHours() == Math.floor(12 - 1.5));
void (d.getMinutes() == 43);
void (d.getUTCMinutes() == 43);
void (d.getSeconds() == 14);
void (d.getUTCSeconds() == 14);
void (d.getMilliseconds() == 121);
void (d.getUTCMilliseconds() == 121);

/* 3. test case */
var d = new Date(0);

void (d.getFullYear() == 1970);
void (d.getUTCFullYear() == 1970);
void (d.getMonth() == 0);
void (d.getUTCMonth() == 0);
void (d.getDate() == 1);
void (d.getUTCDate() == 1);
void (d.getDay() == 4);
void (d.getUTCDay() == 4);
void (d.getHours() == 0 - (d.getTimezoneOffset() / 60));
void (d.getUTCHours() == 0);
void (d.getMinutes() == 0);
void (d.getUTCMinutes() == 0);
void (d.getSeconds() == 0);
void (d.getUTCSeconds() == 0);
void (d.getMilliseconds() == 0);
void (d.getUTCMilliseconds() == 0);

/* 4. test case */
var d = new Date("abcd");
void (isNaN (d));

void (isNaN (d.getFullYear()));
void (isNaN (d.getUTCFullYear()));
void (isNaN (d.getMonth()));
void (isNaN (d.getUTCMonth()));
void (isNaN (d.getDate()));
void (isNaN (d.getUTCDate()));
void (isNaN (d.getDay()));
void (isNaN (d.getUTCDay()));
void (isNaN (d.getHours()));
void (isNaN (d.getUTCHours()));
void (isNaN (d.getMinutes()));
void (isNaN (d.getUTCMinutes()));
void (isNaN (d.getSeconds()));
void (isNaN (d.getUTCSeconds()));
void (isNaN (d.getMilliseconds()));
void (isNaN (d.getUTCMilliseconds()));
void (isNaN (d.getTimezoneOffset()));

/* 5. test case */
void (new Date(2013, -1).getMonth() === 11);
void (new Date(-2, -2).getFullYear() === -3);
void (new Date(30888, 2).getFullYear() === 30888);
void (new Date(-1, -1).getFullYear() === -2);
void (new Date(-1, -1, -1).getMonth() === 10);
void (new Date(-1, -1, -1, -1).getDate() === 28);
void (new Date(-1, -1, -1, -1, -1).getHours() === 22);
void (new Date(-1, -1, -1, -1, -1, -1).getMinutes() === 58);
void (new Date(-1, -1, -1, -1, -1, -1, -1).getSeconds() === 58);
void (new Date(-1, -1, -1, -1, -1, -1, -1, -1).getMilliseconds() === 999);

/* 6. test case */
void (isNaN(new Date(20000000, 0).getFullYear()));
void (new Date(0, 0).getFullYear() === 1900);
void (new Date(1.2, 0).getFullYear() === 1901);

/* 7. test case */
/* A Number can exactly represent all integers from -9,007,199,254,740,992 to 9,007,199,254,740,992 (21.1.2.8 and 21.1.2.6).
   A time value supports a slightly smaller range of -8,640,000,000,000,000 to 8,640,000,000,000,000 milliseconds. */
void ((new Date(8640000000000000).getFullYear()) == 275760);
void (isNaN(new Date(8640000000000001).getFullYear()));
void ((new Date(-8640000000000000).getFullYear()) == -271821);
void (isNaN(new Date(-8640000000000001).getFullYear()));

/* 8. test case */
void ((new Date(-271821, 3, 21).getFullYear()) == -271821);
void (isNaN(new Date(1970, 0, -100000000).getFullYear())); 
void (new Date(1970, 0, -100000000 + 1).getFullYear() == -271821);
void (isNaN(new Date(1970, 0, 100000000 + 2).getFullYear())); 
void (new Date(1970, 0, 100000000).getFullYear() == 275760);
void (isNaN(new Date(4294967295, -51536298411).getFullYear()));
void ((new Date(4294967295, -51536300000).getFullYear()) == 275628);
