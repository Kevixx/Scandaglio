import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_parser.dart';

void main() {
  group('MermaidFlowchartParser', () {
    const parser = MermaidFlowchartParser();

    test('parses English and Italian workflow .mmd assets into 4 layers', () {
      for (final file in [
        'assets/diagrams/workflow_en.mmd',
        'assets/diagrams/workflow_it.mmd',
      ]) {
        final source = File(file).readAsStringSync();
        final chart = parser.parse(source);

        expect(
          chart.nodes.keys,
          ['purchases', 'ingredients', 'recipes', 'pricing', 'stock'],
        );
        expect(chart.layers, [
          ['purchases'],
          ['ingredients'],
          ['recipes'],
          ['pricing', 'stock'],
        ]);
        expect(chart.edges.length, 4);
        expect(chart.edges.every((e) => e.label.isNotEmpty), isTrue);
        expect(chart.nodes.values.every((n) => n.subtitle.isNotEmpty), isTrue);
      }
    });

    test('handles implicit nodes and unlabelled edges without crashing', () {
      final chart = parser.parse('''
%% Comment line
graph TD
  a --> b
''');
      expect(chart.nodes.keys, ['a', 'b']);
      expect(chart.edges.single.label, isEmpty);
      expect(chart.layers, [
        ['a'],
        ['b'],
      ]);
    });
  });
}
