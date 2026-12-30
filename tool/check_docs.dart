import 'dart:io';

/// Directories that never contain project documentation.
const Set<String> _ignoredDirectories = <String>{
  '.git',
  '.dart_tool',
  '.idea',
  '.vscode',
  'build',
  'node_modules',
};

final RegExp _fencePattern = RegExp(
  r'^```[^\n]*\n.*?^```[ \t]*$',
  multiLine: true,
  dotAll: true,
);

final RegExp _inlineCodePattern = RegExp(r'`[^`\n]*`');
final RegExp _linkPattern = RegExp(r'!?\[[^\]]*\]\(([^)\n]+)\)');
final RegExp _schemePattern = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:');
final RegExp _titlePattern = RegExp(r"""\s+["'].*$""");

/// Markdown files that live outside the repository root but are not checked.
const Set<String> _ignoredFiles = <String>{'.dart_tool'};

int _checkedLinks = 0;
final List<String> _errors = <String>[];

void main() {
  final root = Directory.current;
  final markdownFiles = <File>[];
  _collectMarkdown(root, markdownFiles);

  for (final file in markdownFiles) {
    _checkFile(file);
  }

  if (_errors.isEmpty) {
    stdout.writeln(
      '文档链接检查通过：${markdownFiles.length} 个 Markdown 文件，'
      '$_checkedLinks 个相对链接。',
    );
    return;
  }

  stderr.writeln('发现 ${_errors.length} 个无效链接：');
  for (final error in _errors) {
    stderr.writeln('  $error');
  }
  exitCode = 1;
}

void _collectMarkdown(Directory directory, List<File> files) {
  final entities = directory.listSync(followLinks: false)
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final entity in entities) {
    final name = entity.uri.pathSegments.where((part) => part.isNotEmpty).last;
    if (entity is Directory) {
      if (_ignoredDirectories.contains(name) ||
          name == '.dart_tool' ||
          name.startsWith('.')) {
        continue;
      }
      _collectMarkdown(entity, files);
    } else if (entity is File) {
      // Hidden generated folders such as .dart_tool are skipped above.
      final basename = entity.path.split(Platform.pathSeparator).last;
      if (name.endsWith('.md') &&
          !_ignoredFiles.contains(basename) &&
          !basename.startsWith('.')) {
        files.add(entity);
      }
    }
  }
}

void _checkFile(File file) {
  final text = file.readAsStringSync();
  final withoutCode = text
      .replaceAll(_fencePattern, '')
      .replaceAll(_inlineCodePattern, '');

  for (final match in _linkPattern.allMatches(withoutCode)) {
    var target = match.group(1)!.trim();
    if (target.startsWith('<') && target.endsWith('>')) {
      target = target.substring(1, target.length - 1);
    }
    target = target.replaceFirst(_titlePattern, '').trim();

    if (target.isEmpty ||
        target.startsWith('#') ||
        _schemePattern.hasMatch(target)) {
      continue;
    }

    final withoutFragment = target.split('#').first.split('?').first;
    if (withoutFragment.isEmpty) {
      continue;
    }

    _checkedLinks++;
    final resolved = file.parent.uri.resolve(withoutFragment).toFilePath();
    final exists =
        File(resolved).existsSync() || Directory(resolved).existsSync();
    if (!exists) {
      _errors.add('${file.path} -> $target');
    }
  }
}
