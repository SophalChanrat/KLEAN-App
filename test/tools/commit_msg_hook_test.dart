import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs the real hook the way git does, so this catches a broken regex and a
/// lost executable bit alike.
void main() {
  const hook = '.githooks/commit-msg';

  late Directory tmp;

  setUpAll(() {
    tmp = Directory.systemTemp.createTempSync('commit_msg_hook');
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  int run(String message) {
    final file = File('${tmp.path}/COMMIT_EDITMSG')..writeAsStringSync(message);
    return Process.runSync('sh', [hook, file.path]).exitCode;
  }

  test('the hook is committed executable', () {
    final mode = Process.runSync('git', [
      'ls-files',
      '-s',
      hook,
    ]).stdout.toString();
    expect(mode, startsWith('100755 '), reason: 'git has it as $mode');
  });

  group('accepts', () {
    const valid = [
      'feat(reviews): compute rating aggregates in a Cloud Function',
      'fix(router): guard extra casts on map and verification routes',
      'chore: apply dart format across lib/',
      'refactor(theme): route the pixel-identical raw colours through the tokens',
      'test(theme): lock out raw colours outside the token file',
      'docs: record Phase 3 progress, correct the raw-colour count, add M-22',
      'build: adopt the strict analyzer config and drive it to zero (item 17)',
      'feat(api)!: drop the v1 endpoints',
      'fix(ui/widgets): tighten the retry target',
    ];

    for (final message in valid) {
      test(message, () => expect(run(message), 0));
    }
  });

  group('rejects', () {
    // The three from the audit's §11, plus the near misses.
    const invalid = [
      'final code',
      'resolve conflict',
      'profile page done',
      'feat - add reviews',
      'Feat(reviews): capitalised type',
      'feat(reviews):no space after the colon',
      'feat(reviews):',
      'wip(reviews): unknown type',
    ];

    for (final message in invalid) {
      test(message, () => expect(run(message), 1));
    }
  });

  group('passes through what git writes itself', () {
    const generated = [
      "Merge branch 'main' of https://github.com/SophalChanrat/KLEAN-App",
      'Revert "feat(reviews): compute rating aggregates"',
      'fixup! feat(reviews): compute rating aggregates',
      'squash! feat(reviews): compute rating aggregates',
    ];

    for (final message in generated) {
      test(message, () => expect(run(message), 0));
    }
  });

  test('ignores comment lines and leading blanks', () {
    expect(run('\n# a comment git adds\nfeat(x): a real subject\n'), 0);
  });
}
