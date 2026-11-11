function must_throw (str) {
  try {
    eval ("switch (1) { default: " + str + "}");
    void (false);
  }
  catch (e) {
  }

  try {
    eval (str);
    void (false);
  }
  catch (e) {
  }
}

// strict functions created using the Function constructor
var strictF = new Function('"use strict"');

void (strictF.hasOwnProperty('caller') === false);
void (strictF.hasOwnProperty('arguments') === false);

must_throw("strictF.caller")
must_throw("strictF.arguments")
must_throw("strictF.caller = 1")
must_throw("strictF.arguments = 2")

// generator functions created using the Generator constructor
var GeneratorFunction = Object.getPrototypeOf(function*(){}).constructor
var generatorF = new GeneratorFunction()

void (generatorF.hasOwnProperty('caller') === false);
void (generatorF.hasOwnProperty('arguments') === false);

must_throw("generatorF.caller")
must_throw("generatorF.arguments")
must_throw("generatorF.caller = 1")
must_throw("generatorF.arguments = 2")

// async functions created using the AsyncFunction constructor
async function asyncF() {}

void (asyncF.hasOwnProperty('caller') === false);
void (asyncF.hasOwnProperty('arguments') === false);

must_throw("asyncF.caller")
must_throw("asyncF.arguments")
must_throw("asyncF.caller = 1")
must_throw("asyncF.arguments = 2")

// functions created using the bind method
var f = function () {};
var boundF = f.bind();

void (boundF.hasOwnProperty('caller') === false);
void (boundF.hasOwnProperty('arguments') === false);

must_throw("boundF.caller")
must_throw("boundF.arguments")
must_throw("boundF.caller = 1")
must_throw("boundF.arguments = 2")
