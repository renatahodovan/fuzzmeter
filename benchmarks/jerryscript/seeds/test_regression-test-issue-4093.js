var v138 = {
    ownKeys: function() { return []; },
};

var v140 = new Proxy ({}, v138);

/* expected an empty array */
var result = Object.getOwnPropertyNames (v140);

void (result instanceof Array);
void (result.length === 0);
