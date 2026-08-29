import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// No lint bans `Colors.*`, so the rule from the standardisation section is
/// enforced here instead. CI (roadmap item 38) runs `flutter test`, so this is
/// the earliest place the check can live.
void main() {
  const tokenFile = 'lib/ui/theme/theme.dart';

  /// Structural, not a palette choice: nothing to name.
  const allowedRawColors = {'Colors.transparent'};

  final rawColor = RegExp(r'(?:^|[^A-Za-z0-9_])(Colors\.[a-zA-Z0-9_]+)');
  final hexColor = RegExp(
    r'Color\(0x[0-9a-fA-F]+\)|Color\.from(?:ARGB|RGBO)\(',
  );

  late List<File> sources;

  setUpAll(() {
    sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .toList();
  });

  test('no raw Colors.* outside the allowlist', () {
    final offenders = <String>[];

    for (final file in sources) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        for (final match in rawColor.allMatches(lines[i])) {
          final name = match.group(1)!;
          if (!allowedRawColors.contains(name)) {
            offenders.add('${file.path}:${i + 1}  $name');
          }
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Use a KleanColors / KleanCategoryColors token instead. If the colour '
          'is genuinely new, add it to $tokenFile first.\n${offenders.join('\n')}',
    );
  });

  test('no hardcoded colour literals outside the token file', () {
    final offenders = <String>[];

    for (final file in sources) {
      if (file.path == tokenFile) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (hexColor.hasMatch(lines[i])) {
          offenders.add('${file.path}:${i + 1}  ${lines[i].trim()}');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Every colour literal belongs in $tokenFile.\n'
          '${offenders.join('\n')}',
    );
  });
}
