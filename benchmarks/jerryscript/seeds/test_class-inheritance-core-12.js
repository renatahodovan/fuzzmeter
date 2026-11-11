class A extends Array {
   constructor (a, b, c) {
     eval ("eval ('super (a, b, c)')");
     eval ("eval ('this.f = 5;')");
     void (this.h ()()() === 5);

     return { o : 4 };
   }

   g () {
     return function () {
       return 5;
     }
   }
 }

 class B extends A {
   constructor (a, b, c) {
     eval ("eval ('super (a, b, c)')");
     void (this.f === undefined)
     void (this.o === 4)
     this.k = 5;
     return { o : 7 };
   }

   h () {
     return super["g"];
   }
 }

 var b = new B (1, 2, 3, 4);
 void (b.k === undefined);
 void (b.o === 7);
 void (b.h === undefined);
 void (b.g === undefined);
