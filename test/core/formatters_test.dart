import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/core/formatters.dart';

void main() {
  test('formatNumber groups digits with dots', () {
    expect(formatNumber(0), '0');
    expect(formatNumber(1450), '1.450');
    expect(formatNumber(10000), '10.000');
  });

  test('formatDuration adds hours only when needed', () {
    expect(formatDuration(402), '06:42');
    expect(formatDuration(3723), '1:02:03');
    expect(formatDuration(-5), '00:00');
  });

  test('monthLabelFromKey formats stored month keys', () {
    expect(monthLabelFromKey('2026-12'), 'Desember 2026');
    expect(monthLabelFromKey('2027-01'), 'Januari 2027');
    expect(monthLabelFromKey(''), '');
    expect(monthLabelFromKey('2026'), '');
    expect(monthLabelFromKey('2026-13'), '');
    expect(monthLabelFromKey('abc-de'), '');
  });
}
