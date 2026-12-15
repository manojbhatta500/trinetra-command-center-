// Rewrites GROWTH_TRACKER.md (Flutter app only) from git history.
// Run from the project root: dart run tool/growth_tracker.dart
//
// Only committed code is counted: one row per day, using that day's last
// commit. Nothing is stored between runs, so the numbers never drift.
import 'dart:convert';
import 'dart:io';

const _output = 'GROWTH_TRACKER.md';
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

class Snapshot {
  Snapshot(this.date, this.commit);

  final String date;
  final String commit;
  final files = <String>{};
  final features = <String>{};
  int appLines = 0;
  int testLines = 0;

  /// Lines that are not blank and not comments.
  int code = 0;
  int tests = 0;

  int get lines => appLines + testLines;
}

String git(List<String> args) {
  final result = Process.runSync('git', args, stdoutEncoding: utf8);
  // `git grep` exits with 1 when nothing matches, which is fine here.
  if (result.exitCode > 1) {
    stderr.write(result.stderr);
    exit(result.exitCode);
  }
  return result.stdout as String;
}

Snapshot measure(String date, String commit) {
  final snapshot = Snapshot(date, commit);
  final line = RegExp('^$commit:(.+?\\.dart):\\d+:(.*)\$');
  final testCase = RegExp(r'^(test|testWidgets)\(');
  final featurePath = RegExp(r'^lib/features/([^/]+)/');
  var currentFile = '';
  var inBlockComment = false;

  final output = git([
    'grep', '--no-color', '--full-name', '-n', '', commit, //
    '--', 'lib/*.dart', 'test/*.dart',
  ]);
  for (final row in const LineSplitter().convert(output)) {
    final match = line.firstMatch(row);
    if (match == null) continue;
    final path = match[1]!;
    final text = match[2]!.trim();
    if (path != currentFile) {
      currentFile = path;
      inBlockComment = false;
    }

    final bool isCode;
    if (inBlockComment) {
      isCode = false;
      if (text.contains('*/')) inBlockComment = false;
    } else if (text.startsWith('/*')) {
      isCode = false;
      inBlockComment = !text.contains('*/');
    } else {
      isCode = text.isNotEmpty && !text.startsWith('//');
    }

    snapshot.files.add(path);
    final isTest = path.startsWith('test/');
    isTest ? snapshot.testLines++ : snapshot.appLines++;
    if (isCode) snapshot.code++;
    final feature = featurePath.firstMatch(path)?[1];
    if (feature != null) snapshot.features.add(feature);
    if (isTest && isCode && testCase.hasMatch(text)) snapshot.tests++;
  }
  return snapshot;
}

String number(int n) => n.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ',',
    );

String growth(int now, int? before) {
  if (before == null) return '🚀 start';
  final diff = now - before;
  if (diff == 0) return '➖';
  return diff > 0 ? '🟢 +${number(diff)}' : '🔴 -${number(-diff)}';
}

String day(String isoDate) {
  final [year, month, date] = isoDate.split('-').map(int.parse).toList();
  return '$date ${_months[month - 1]} $year';
}

void main() {
  // Newest first, so the first commit seen for a date is that day's last.
  final lastCommit = <String, String>{};
  final log = git(['log', '--format=%ad %h', '--date=short']);
  for (final row in const LineSplitter().convert(log)) {
    final [date, commit] = row.split(' ');
    lastCommit.putIfAbsent(date, () => commit);
  }
  final dates = lastCommit.keys.toList()..sort();
  final days = [for (final date in dates) measure(date, lastCommit[date]!)];
  final now = days.last;
  final before = days.length > 1 ? days[days.length - 2] : null;

  final out = StringBuffer('''
# 📈 Trinetra Command Center Growth (Flutter)

## 📅 ${day(now.date)}

| | Total | Growth |
|---|---:|---:|
| 📏 **Total lines** | **${number(now.lines)}** | ${growth(now.lines, before?.lines)} |
| 📱 App code | ${number(now.appLines)} | ${growth(now.appLines, before?.appLines)} |
| 🧪 Test code | ${number(now.testLines)} | ${growth(now.testLines, before?.testLines)} |
| 💻 Without comments | ${number(now.code)} | ${growth(now.code, before?.code)} |
| 📄 Files | ${number(now.files.length)} | ${growth(now.files.length, before?.files.length)} |
| ✅ Tests | ${number(now.tests)} | ${growth(now.tests, before?.tests)} |
| 📦 Features | ${now.features.length} | ${growth(now.features.length, before?.features.length)} |

📦 ${(now.features.toList()..sort()).join(' · ')}

## 📈 History

| 📅 Date | 📏 Lines | Growth |
|---|---:|---:|
''');
  for (var i = days.length - 1; i >= 0; i--) {
    out.writeln('| ${day(days[i].date)} | ${number(days[i].lines)} '
        '| ${growth(days[i].lines, i == 0 ? null : days[i - 1].lines)} |');
  }

  File(_output).writeAsStringSync(out.toString());
  stdout.writeln('$_output updated: ${number(now.lines)} lines, '
      '${number(now.code)} real code (${now.commit}).');
  if (git(['status', '--porcelain', '--', 'lib', 'test']).isNotEmpty) {
    stdout.writeln('Note: uncommitted changes in lib/ or test/ are not counted.');
  }
}
