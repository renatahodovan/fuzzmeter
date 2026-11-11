var r = /(?:(?:^b?)*)*a/.exec("bbba")

void (r !== null);
void (r.index === 3);
void (r[0] === "a");
