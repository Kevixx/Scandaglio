import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_parser.dart';

void main() {
  group('MermaidFlowchartParser', () {
    const parser = MermaidFlowchartParser();

    test(
      'parses English and Italian multi-entry workflow .mmd assets into '
      '3 hub-and-spoke layers',
      () {
        for (final file in [
          'assets/diagrams/workflow_en.mmd',
          'assets/diagrams/workflow_it.mmd',
        ]) {
          final source = File(file).readAsStringSync();
          final chart = parser.parse(source);

          expect(chart.nodes.keys, [
            'ai',
            'ingredients',
            'purchases',
            'recipes',
            'pricing',
            'stock',
          ]);
          expect(chart.layers, [
            ['ai', 'ingredients', 'purchases'],
            ['recipes'],
            ['pricing', 'stock'],
          ]);
          expect(chart.edges.length, 5);
          expect(chart.edges.every((e) => e.label.isNotEmpty), isTrue);
          expect(
            chart.nodes.values.every((n) => n.subtitle.isNotEmpty),
            isTrue,
          );

          final byPair = {for (final e in chart.edges) (e.from, e.to): e};
          expect(byPair[('ai', 'recipes')]?.dashed, isTrue);
          expect(byPair[('ai', 'recipes')]?.bidirectional, isFalse);
          expect(byPair[('ingredients', 'recipes')]?.dashed, isFalse);
          expect(
            byPair[('ingredients', 'recipes')]?.bidirectional,
            isTrue,
          );
          expect(byPair[('purchases', 'recipes')]?.dashed, isTrue);
          expect(byPair[('recipes', 'pricing')]?.bidirectional, isTrue);
          expect(byPair[('recipes', 'stock')]?.bidirectional, isFalse);
        }
      },
    );

    test(
      'parses solid, bidirectional, dashed, and unlabelled edges cleanly',
      () {
        final chart = parser.parse('''
%% Comment line
graph TD
  a --> b
  b <-->|"Two-way"| c
  a -.->|"Optional"| c
  c <-.->|"Optional sync"| d
''');
        expect(chart.nodes.keys, ['a', 'b', 'c', 'd']);
        expect(chart.layers, [
          ['a'],
          ['b'],
          ['c'],
          ['d'],
        ]);
        expect(chart.edges[0].label, isEmpty);
        expect(chart.edges[0].bidirectional, isFalse);
        expect(chart.edges[0].dashed, isFalse);

        expect(chart.edges[1].label, 'Two-way');
        expect(chart.edges[1].bidirectional, isTrue);
        expect(chart.edges[1].dashed, isFalse);

        expect(chart.edges[2].label, 'Optional');
        expect(chart.edges[2].bidirectional, isFalse);
        expect(chart.edges[2].dashed, isTrue);

        expect(chart.edges[3].label, 'Optional sync');
        expect(chart.edges[3].bidirectional, isTrue);
        expect(chart.edges[3].dashed, isTrue);
      },
    );
  });
}
