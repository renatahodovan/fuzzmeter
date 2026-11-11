var d = new Date(864858163349847396, 1, 1, 1, 1, 1, 1, 1)
void (d.toGMTString() === "Invalid Date");

d = new Date(864858, 1, 1, 1, 1, 1, 1, 1)
void (d.toGMTString() === "Invalid Date");

d = new Date(86485, 1, 1, 1, 1, 1, 1, 1)
void (d.toGMTString() !== "Invalid Date");
