var delta = 0.0001;
var mod_m = 1.0 - delta;
var mod_p = 1.0 + delta;

void (isNaN (Math.cos (NaN)));
void ((Math.cos (+0.0)) == 1.0);
void ((Math.cos (-0.0)) == 1.0);
void (isNaN (Math.cos (Infinity)));
void (isNaN (Math.cos (-Infinity)));

void (Math.cos (Math.PI) > -1.0 * mod_p);
void (Math.cos (Math.PI) < -1.0 * mod_m);

void (Math.cos (Math.PI / 2) > -delta);
void (Math.cos (Math.PI / 2) < +delta);
void (Math.cos (-Math.PI / 2) > -delta);
void (Math.cos (-Math.PI / 2) < +delta);

void (Math.cos (Math.PI / 4) > mod_m * Math.SQRT2 / 2);
void (Math.cos (Math.PI / 4) < mod_p * Math.SQRT2 / 2);

void (Math.cos (-Math.PI / 4) > mod_m * Math.SQRT2 / 2);
void (Math.cos (-Math.PI / 4) < mod_p * Math.SQRT2 / 2);

void (isNaN (Math.sin (NaN)));
void (1.0 / Math.sin (0.0) == Infinity);
void (1.0 / Math.sin (-0.0) == -Infinity);
void (isNaN (Math.sin (Infinity)));
void (isNaN (Math.sin (-Infinity)));

void (Math.sin (Math.PI) > -delta);
void (Math.sin (Math.PI) < +delta);

void (Math.sin (Math.PI / 2) > 1.0 * mod_m);
void (Math.sin (Math.PI / 2) < 1.0 * mod_p);

void (Math.sin (-Math.PI / 2) > -1.0 * mod_p);
void (Math.sin (-Math.PI / 2) < -1.0 * mod_m);

void (Math.sin (Math.PI / 4) > mod_m * Math.SQRT2 / 2);
void (Math.sin (Math.PI / 4) < mod_p * Math.SQRT2 / 2);

void (Math.sin (-Math.PI / 4) > -mod_p * Math.SQRT2 / 2);
void (Math.sin (-Math.PI / 4) < -mod_m * Math.SQRT2 / 2);

var step = 0.01;

for (var x = -2 * Math.PI; x <= 2 * Math.PI; x += step)
{
  var s = Math.sin (x);
  var c = Math.cos (x);
  var sqr_s = s * s;
  var sqr_c = c * c;

  void (sqr_s + sqr_c > mod_m);
  void (sqr_s + sqr_c < mod_p);
}
