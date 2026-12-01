@TestOn('vm')
library;

import 'package:angulardart/src/runtime/dom_helpers.dart';
import 'package:angulardart/src/runtime/server_render_node.dart';
import 'package:test/test.dart';

// CER3-91: an attribute binding that turns null removes the attribute on a
// render node, as it does on an element. Before, `updateRenderAttribute`
// skipped a null on a render node, and the last value stayed.
void main() {
  test('a null value removes the attribute from a render node', () {
    final node = ServerRenderNode('div');
    updateRenderAttribute(node, 'aria-busy', 'true');
    expect(node.toHtml(), contains('aria-busy="true"'));
    updateRenderAttribute(node, 'aria-busy', null);
    expect(node.toHtml(), isNot(contains('aria-busy')), reason: 'null removes it');
  });

  test('a value after a null sets it again', () {
    final node = ServerRenderNode('div');
    updateRenderAttribute(node, 'title', 'One');
    updateRenderAttribute(node, 'title', null);
    updateRenderAttribute(node, 'title', 'Two');
    expect(node.toHtml(), contains('title="Two"'));
  });
}
