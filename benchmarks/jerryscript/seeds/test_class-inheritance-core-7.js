class C extends Array {
   constructor () {
     var a = eval ('super (1, 2); 5');
     void (a === 5);
   }
 }

 class D extends C {
   constructor () {
      var a = eval ("eval ('super (1, 2); 3')");
      void (a === 3);
   }
 }

 var d = new D;

 void (JSON.stringify (d) === "[1,2]");
