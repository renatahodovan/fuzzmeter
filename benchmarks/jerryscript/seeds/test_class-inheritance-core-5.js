class A extends Array {
   constructor (a, b, c) {
     eval ("eval ('super (a, b, c)')");
     eval ("eval ('this.f = 5;')");
   }
 }

 class B extends A { }

 var b = new B (1, 2, 3, 4);
 void (b.f === 5);
 void (b.length === 3);
