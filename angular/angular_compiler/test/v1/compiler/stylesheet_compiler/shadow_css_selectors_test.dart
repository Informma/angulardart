import 'dart:async';

import 'package:angulardart_compiler/v1/src/compiler/stylesheet_compiler/shadow_css.dart';
import 'package:angulardart_compiler/v2/context.dart';
import 'package:logging/logging.dart';
import 'package:test/test.dart';

// CER3-96: the shim carries :has(), :is(), :where() and a compound :not(),
// whose arguments csslib 1.0.2 reads as an `an+b` expression, and fails on a
// selector it cannot read. Before, such a rule came out broken and its braces
// swallowed the rules after it, with only a warning.
String shim(String css) => runZoned(() => shimShadowCss(css, 'content', 'host'), zoneValues: {#buildLog: Logger.root})
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(RegExp(r'\s*\{\s*'), '{')
    .replaceAll(RegExp(r'\s*\}\s*'), '}')
    .trim();

void main() {
  test(':has() keeps its selector whole, scoped, and the rule after it', () {
    expect(shim('tr:has(a.x:focus-visible) > td {} .z {}'),
        'tr:has(a.x:focus-visible.content).content > td.content{}.z.content{}');
  });

  test(':is() and :where() keep their selector lists, scoped', () {
    expect(shim(':is(.a, .b) .c {}'), ':is(.a.content,.b.content).content .c.content{}');
    expect(shim(':where(.a .b) {}'), ':where(.a.content .b.content).content{}');
  });

  test('a compound :not() is kept as written; a simple one prints as before', () {
    expect(shim('.x:not(.a.b) {}'), '.x:not(.a.b).content{}');
    expect(shim('.x:not(.a) {}'), '.x:not(.a).content{}');
  });

  test('after ::ng-deep, the selector inside is not scoped', () {
    expect(shim('x ::ng-deep tr:has(.y) {}'), 'x.content tr:has(.y){}');
  });

  test('nested: :is() around a compound :not()', () {
    expect(shim(':is(.a:not(.b .c)) {}'), ':is(.a:not(.b .c).content).content{}');
  });

  test('a selector the shim cannot read fails the build', () {
    expect(() => shim('.a:has( {} .b {}'), throwsA(isA<BuildError>()));
  });
}
