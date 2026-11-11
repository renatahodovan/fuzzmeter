// TODO: enable this test when super keyword is supported for normal functions
/*
var console = { assert : assert };

class C1 {
  f () {
    return 5;
  }
}

class C2 extends C1 {
  f () {
    assert (super.f () === 5);

    class G {
      g () {
        assert (super.f === undefined);
        assert (super.toString () === "[object Object]");
        var a = super.valueOf ();
        try {
          a ();
          assert (false);
        } catch (e) {
          assert (e instanceof TypeError);
        }
      }

      constructor () {
        // Test to overwrite the current lit-object
        console.assert (Object.getPrototypeOf (this) === G.prototype);

        try {
          eval ("super ()");
          assert (false);
        } catch (e) {
          assert (e instanceof SyntaxError);
        }
      }
    }

    var g = new G ();
    g.g ();
  }
}

(new C2).f ();
*/
