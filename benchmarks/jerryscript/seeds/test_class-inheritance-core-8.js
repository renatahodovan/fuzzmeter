var A = Array;
 var order = 0;

 function f () {
   order++;

   return function () {
     return A;
   }
 }

 var B = class extends f ()() {
   constructor () {
     void (++order === 2);
     eval ("eval ('super (1, 2, 3, 4)')");
     try {
       super (1, 2, 3, 4, 5)
       void (false);
     } catch (e) {
       void (e instanceof ReferenceError)
     }

     void (this.g ()()()() === 10);
     void (eval ("eval ('this.g ()')()")()() === 10);
     void (eval ("eval ('this.g ()')")()()() === 10);
     void (eval ("eval ('this.g ()()()')")() === 10);
     void (eval ("eval ('this.g')")()()()() === 10);
     this.push (5);
     void (this.length === 5)
     eval ('this.push (6)');
     void (this.length === 6);
     eval ("eval ('this.push (7)')");
     this.j = 6;
     return;
   }
 }

 var C = class extends B {
   g () {
     return function () {
       return () => {
         return 10;
       }
     }
   }
 }

 var D = class D extends C {
    constructor () {
      super ();
      this.k = 5;
      return
    }

    g () {
      return eval ('super["g"]');
    }
 }

 void (order === 1);

 var d = new D;
 void (d.length === 7);
 void (d.k === 5);
 void (d.j === 6);
 void (d instanceof D);
 void (d instanceof C);
 void (d instanceof B);
 void (d instanceof f ()());
 void (JSON.stringify (d) === "[1,2,3,4,5,6,7]");
