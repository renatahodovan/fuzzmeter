var d = new Date(1999, 1, 1);
void (d.getYear() === 99);
d = new Date(1874, 4, 9);
void (d.getYear() === -26);
d = new Date(2015, 8, 17);
void (d.getYear() === 115);
d = new Date(NaN);
void (isNaN (d.getYear()));

var d = new Date();
d.setYear(91);
void (d.getFullYear() === 1991 && d.getYear() === 91);

d = new Date();
d.setYear(NaN);
void (isNaN(d.valueOf()));

d = new Date();
d.setYear(2015);
void (d.getFullYear() === 2015);

d = new Date(2000, 1, 29);
d.setYear(2004);
void (d.getFullYear() === 2004 && d.getMonth() === 1 && d.getDate() === 29);
d.setYear(2015);
void (d.getFullYear() === 2015 && d.getMonth() === 2 && d.getDate() === 1);

void (/Thu, 17 Sep 2015 \d{2}:\d{2}:\d{2} GMT/.test (new Date("2015-09-17").toGMTString()));

d = new Date(NaN);
void (d.toGMTString() === "Invalid Date");
