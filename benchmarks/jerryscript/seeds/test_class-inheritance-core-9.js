var order = 0;

 try {
   var A = class extends null {
     constructor () {
       order++;
     }
   }

   new A;
 } catch (e) {
   void (order === 1);
   void (e instanceof ReferenceError);
 }
