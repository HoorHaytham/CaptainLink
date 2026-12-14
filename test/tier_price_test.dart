import 'package:captain_link/models/tier.dart';
import 'package:captain_link/screens/coach/subscription_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tier prices (SPEC §7, decided Dec 14)', () {
    expect(Tier.values.map((t) => t.priceEgp), [0, 299, 699, 1199]);
  });

  test('egp() adds a thousands separator', () {
    expect(egp(0), '0');
    expect(egp(299), '299');
    expect(egp(1199), '1,199');
    expect(egp(1234567), '1,234,567');
  });
}
