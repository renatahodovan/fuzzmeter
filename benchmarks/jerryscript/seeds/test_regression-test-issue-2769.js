delete JSON[Symbol.toStringTag];
JSON[Symbol.toStringTag ] = "𖠀";
void (Map.prototype.toString.call(JSON) === "[object 𖠀]");
