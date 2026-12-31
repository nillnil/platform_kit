import 'dart:io';

final class _Fixture {
  const _Fixture(
    this.name,
    this.source, {
    required this.shouldAnalyzeCleanly,
    this.mustContain = const <String>[],
  });

  final String name;
  final String source;
  final bool shouldAnalyzeCleanly;
  final List<String> mustContain;
}

const List<_Fixture> _fixtures = <_Fixture>[
  _Fixture('cupertino_entry', '''
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';

Object kit() => const CupertinoKit();
Object app() => PlatformApp;
Object button() => PlatformButton;
''', shouldAnalyzeCleanly: true),
  _Fixture('material_entry', '''
import 'package:platform_kit_material/platform_kit_material.dart';

Object kit() => const MaterialKit();
Object app() => PlatformHost;
Object button() => PlatformButton;
''', shouldAnalyzeCleanly: true),
  _Fixture('core_kit_entry', '''
import 'package:flutter/widgets.dart';
import 'package:platform_kit_core/kit.dart';

final class CustomKit extends PlatformKit {
  const CustomKit() : super(id: 'custom');

  @override
  bool supports() => true;

  @override
  PlatformButtonBuilder get buttonBuilder => const CustomButtonBuilder();
}

final class CustomButtonBuilder implements PlatformButtonBuilder {
  const CustomButtonBuilder();

  @override
  Widget buildButton(BuildContext context, PlatformButtonSpec spec) {
    return Text(spec.label);
  }
}

Object kit() => const CustomKit();
Object builder() => const CustomButtonBuilder();
''', shouldAnalyzeCleanly: true),
  _Fixture(
    'cupertino_hides_material',
    '''
import 'package:platform_kit_cupertino/platform_kit_cupertino.dart';

Object forbidden() => MaterialKit;
''',
    shouldAnalyzeCleanly: false,
    mustContain: <String>['MaterialKit'],
  ),
  _Fixture(
    'material_hides_cupertino',
    '''
import 'package:platform_kit_material/platform_kit_material.dart';

Object forbidden() => CupertinoKit;
''',
    shouldAnalyzeCleanly: false,
    mustContain: <String>['CupertinoKit'],
  ),
  _Fixture(
    'kit_entry_hides_app',
    '''
import 'package:platform_kit_core/kit.dart';

Object forbidden() => PlatformApp;
''',
    shouldAnalyzeCleanly: false,
    mustContain: <String>['PlatformApp'],
  ),
  _Fixture(
    'kit_entry_hides_host',
    '''
import 'package:platform_kit_core/kit.dart';

Object forbidden() => PlatformHost;
''',
    shouldAnalyzeCleanly: false,
    mustContain: <String>['PlatformHost'],
  ),
  _Fixture(
    'removed_platform_api',
    '''
import 'package:platform_kit/platform_kit.dart';

Object environment() => PlatformEnvironment;
Object platforms() => const MaterialKit().platforms;
''',
    shouldAnalyzeCleanly: false,
    mustContain: <String>['PlatformEnvironment', 'platforms'],
  ),
];

Future<void> main() async {
  final Directory scriptDirectory = File.fromUri(Platform.script).parent;
  final Directory workspaceRoot = scriptDirectory.parent;
  final Directory packageRoot = Directory(
    workspaceRoot.uri.resolve('tool/contract_suite').toFilePath(),
  );
  final Directory temporaryDirectory = Directory(
    packageRoot.uri.resolve('_export_surface_check_tmp').toFilePath(),
  );

  stdout.writeln('检查导出边界：${_fixtures.length} 个临时样例（位于 tool/contract_suite 下）。');
  if (temporaryDirectory.existsSync()) {
    temporaryDirectory.deleteSync(recursive: true);
  }
  temporaryDirectory.createSync(recursive: true);

  int failures = 0;
  try {
    for (final _Fixture fixture in _fixtures) {
      final File file = File(
        temporaryDirectory.uri.resolve('${fixture.name}.dart').toFilePath(),
      )..writeAsStringSync(fixture.source);
      final ProcessResult result = await Process.run(
        Platform.resolvedExecutable,
        <String>['analyze', '--fatal-infos', file.path],
        workingDirectory: packageRoot.path,
      );
      final String output = '${result.stdout}\n${result.stderr}';
      final bool passed;
      if (fixture.shouldAnalyzeCleanly) {
        passed = result.exitCode == 0;
      } else {
        passed =
            result.exitCode != 0 && fixture.mustContain.every(output.contains);
      }
      if (passed) {
        stdout.writeln('  ✓ ${fixture.name}');
      } else {
        failures++;
        stderr.writeln('  ✗ ${fixture.name}（退出码 ${result.exitCode}）');
        stderr.writeln(output.trim());
      }
    }
  } finally {
    if (temporaryDirectory.existsSync()) {
      temporaryDirectory.deleteSync(recursive: true);
    }
  }

  if (failures > 0) {
    stderr.writeln('导出边界检查失败：$failures 个样例不符合预期。');
    exitCode = 1;
    return;
  }
  stdout.writeln('导出边界检查通过。');
}
