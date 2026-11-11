/* Test the Date.prototype.toJSON method's internal operation order
 * by creating a Proxy to catch the method invokations.
 */
var found = [];

var target = {
  toString: function() { return "TARGET_toString"; },
  toISOString: function() { return "TARGET_toISOString"; }
};

var prox = new Proxy(target, {
  get: function(trg, key) {
    found.push(key);
    return trg[key];
  }
});

/* Date.prototype.toJSON -> ... -> <target>.toISOString() */
var json_result = Date.prototype.toJSON.call(prox);
void (json_result === "TARGET_toISOString");

/* Data.prototype.toJSON -> toPrimitive -> Get -> [[Get]]
 * The first element in the "found" properties should be the "@@toPrimitive" well-known Symbol.
 */
void (found[0] === Symbol.toPrimitive);

/* Date.prototype.toJSON -> Invoke -> GetMethod -> GetV -> [[Get]]
 * All other elements are "methods" and there should be no duplicates.
 */
var methods = found.slice(1);
void (methods.toString() === "valueOf,toString,toISOString");
