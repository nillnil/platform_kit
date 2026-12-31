import 'dart:io';

const List<String> _analyzedDirectories = <String>[
  'packages/platform_kit_core',
  'packages/platform_kit_material',
  'packages/platform_kit_cupertino',
  'packages/platform_kit',
  'tool/contract_suite',
  'examples/gallery',
];

const List<String> _testedDirectories = <String>[
  'packages/platform_kit_core',
  'tool/contract_suite',
  'examples/gallery',
];

Future<void> main(List<String> arguments) async {
  final options = arguments.toSet();
  final knownOptions = <String>{
    '--skip-format',
    '--skip-analyze',
    '--skip-tests',
    '--skip-build',
  };
  final unknown = options.difference(knownOptions);
  if (unknown.isNotEmpty) {
    stderr.writeln('未知参数：${unknown.join(', ')}');
    stderr.writeln('可用参数：${knownOptions.join(' ')}');
    exitCode = 64;
    return;
  }

  stdout.writeln('== PlatformKit 本地校验 ==');

  if (!options.contains('--skip-format')) {
    await _run('dart', <String>[
      'format',
      '--output=none',
      '--set-exit-if-changed',
      'packages',
      'tool',
      'examples',
    ]);
  }

  if (!options.contains('--skip-analyze')) {
    for (final directory in _analyzedDirectories) {
      await _run('flutter', <String>['analyze'], workingDirectory: directory);
    }
  }

  await _run('dart', <String>['tool/check_docs.dart']);
  await _run('dart', <String>['tool/check_export_surface.dart']);

  if (!options.contains('--skip-tests')) {
    for (final directory in _testedDirectories) {
      await _run('flutter', <String>['test'], workingDirectory: directory);
    }
  }

  if (!options.contains('--skip-build')) {
    await _run('flutter', <String>[
      'build',
      'web',
      '--release',
      '--base-href',
      '/gallery/',
    ], workingDirectory: 'examples/gallery');
  }

  stdout.writeln('== 全部校验通过 ==');
}

Future<void> _run(
  String executable,
  List<String> arguments, {
  String? workingDirectory,
}) async {
  final location = workingDirectory == null ? '' : ' ($workingDirectory)';
  stdout.writeln('\n▶ $executable ${arguments.join(' ')}$location');
  final Process process;
  try {
    process = await Process.start(
      executable,
      arguments,
      workingDirectory: workingDirectory == null
          ? null
          : Directory(workingDirectory).absolute.path,
      runInShell: Platform.isWindows,
      mode: ProcessStartMode.inheritStdio,
    );
  } on ProcessException catch (error) {
    stderr.writeln(
      '\n✗ 无法启动命令：$executable ${arguments.join(' ')}$location\n${error.message}',
    );
    exit(1);
  }
  final code = await process.exitCode;
  if (code != 0) {
    stderr.writeln(
      '\n✗ 命令失败（退出码 $code）：$executable ${arguments.join(' ')}$location',
    );
    exit(code);
  }
}
