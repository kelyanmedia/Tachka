import 'package:carpro_uz/features/main/presentation/widgets/main_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('profile tab shows the first name, shortened when long', () {
    expect(tabName('Амир Раджабов'), 'Амир');
    expect(tabName('  Obidjon  '), 'Obidjon');
    expect(tabName('Александрина Петрова'), 'Александ…');
    expect(tabName('', fallback: 'Dilnoza Karimova'), 'Dilnoza');
    expect(tabName('   ', fallback: null), isNull);
  });
}
