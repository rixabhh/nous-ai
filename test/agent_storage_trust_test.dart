import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/agent/data/built_in_tools.dart';
import 'package:nous/features/agent/data/storage_tools.dart';
import 'package:nous/features/agent/domain/agent_tool.dart';
import 'package:path/path.dart' as p;

void main() {
  group('storage trust boundary', () {
    late Directory sandbox;
    late Directory allowedRoot;
    late Directory siblingRoot;
    late File allowedFile;
    late File siblingFile;

    setUp(() async {
      sandbox = await Directory.systemTemp.createTemp('nous_storage_test_');
      allowedRoot = await Directory(p.join(sandbox.path, 'allowed')).create();
      siblingRoot = await Directory(
        p.join(sandbox.path, 'allowed-sibling'),
      ).create();
      allowedFile = await File(
        p.join(allowedRoot.path, 'inside.txt'),
      ).writeAsString('inside');
      siblingFile = await File(
        p.join(siblingRoot.path, 'secret.txt'),
      ).writeAsString('secret');
    });

    tearDown(() async {
      if (await sandbox.exists()) {
        await sandbox.delete(recursive: true);
      }
    });

    test('empty and blank root lists deny every storage operation', () async {
      for (final roots in <List<String>>[
        const [],
        const [' ', '\t', '\n'],
      ]) {
        final tools = _toolsByName(roots);
        final invocations = <String, Map<String, dynamic>>{
          'list_files': {'path': allowedRoot.path},
          'read_file': {'path': allowedFile.path},
          'write_file': {'path': allowedFile.path, 'content': 'changed'},
          'create_folder': {'path': p.join(allowedRoot.path, 'new-folder')},
          'delete_file': {'path': allowedFile.path},
          'move_file': {
            'sourcePath': allowedFile.path,
            'destinationPath': p.join(allowedRoot.path, 'moved.txt'),
          },
          'batch_move_files': {
            'moves': [
              {
                'sourcePath': allowedFile.path,
                'destinationPath': p.join(allowedRoot.path, 'batched.txt'),
              },
            ],
          },
          'organize_directory': {'directory': allowedRoot.path},
          'search_files': {'directory': allowedRoot.path, 'query': 'inside'},
        };

        for (final invocation in invocations.entries) {
          final result = await tools[invocation.key]!.run(invocation.value);
          expect(
            result,
            contains('Access denied'),
            reason: '${invocation.key} must deny access when roots are $roots',
          );
        }
      }

      expect(await allowedFile.readAsString(), 'inside');
    });

    test('canonical containment allows children and rejects escapes', () async {
      final tools = _toolsByName([allowedRoot.path]);
      final readFile = tools['read_file']!;

      expect(await readFile.run({'path': allowedFile.path}), 'inside');
      expect(
        await readFile.run({'path': siblingFile.path}),
        contains('Access denied'),
      );

      final traversalPath = p.join(
        allowedRoot.path,
        '..',
        p.basename(siblingRoot.path),
        p.basename(siblingFile.path),
      );
      expect(
        await readFile.run({'path': traversalPath}),
        contains('Access denied'),
      );

      final escapedWrite = p.join(
        allowedRoot.path,
        '..',
        p.basename(siblingRoot.path),
        'escaped.txt',
      );
      expect(
        await tools['write_file']!.run({
          'path': escapedWrite,
          'content': 'must not be written',
        }),
        contains('Access denied'),
      );
      expect(await File(escapedWrite).exists(), isFalse);
    });

    test('missing paths and root deletion fail closed', () async {
      final deleteFile = _toolsByName([allowedRoot.path])['delete_file']!;

      for (final args in <Map<String, dynamic>>[
        {},
        {'path': '   '},
        {'path': allowedRoot.path},
      ]) {
        expect(await deleteFile.run(args), startsWith('Error:'));
        expect(await allowedRoot.exists(), isTrue);
        expect(await allowedFile.exists(), isTrue);
      }
    });

    test('nested roots cannot authorize deletion of either root', () async {
      final deleteFile = _toolsByName([
        sandbox.path,
        allowedRoot.path,
      ])['delete_file']!;

      expect(
        await deleteFile.run({'path': allowedRoot.path}),
        startsWith('Error:'),
      );
      expect(await allowedRoot.exists(), isTrue);
      expect(await allowedFile.exists(), isTrue);
    });

    test('large text reads and directory listings are bounded', () async {
      final oversized = File(p.join(allowedRoot.path, 'oversized.txt'));
      await oversized.writeAsBytes(
        List<int>.filled(StorageAgentTools.maxTextFileBytes + 1, 65),
      );
      final tools = _toolsByName([allowedRoot.path]);

      expect(
        await tools['read_file']!.run({'path': oversized.path}),
        contains('read limit'),
      );

      for (var i = 0; i <= StorageAgentTools.maxDirectoryEntries; i++) {
        await File(p.join(allowedRoot.path, 'entry-$i.txt')).writeAsString('x');
      }
      expect(
        await tools['list_files']!.run({'path': allowedRoot.path}),
        contains('[TRUNCATED]'),
      );
    });

    test('Downloads alias resolves to the Nous shared folder', () async {
      final listFiles = _toolsByName([
        StorageAgentTools.defaultSharedRoot,
      ])['list_files']!;

      final result = await listFiles.run({'path': 'Downloads'});

      expect(result, isNot(contains('Access denied')));
      expect(result, contains(StorageAgentTools.defaultSharedRoot));
    });

    test('tool risks distinguish reads from mutations', () {
      final tools = _toolsByName([allowedRoot.path]);

      for (final name in ['list_files', 'read_file', 'search_files']) {
        expect(tools[name]!.risk, ToolRisk.external, reason: name);
      }
      for (final name in [
        'write_file',
        'create_folder',
        'delete_file',
        'move_file',
        'batch_move_files',
        'organize_directory',
      ]) {
        expect(tools[name]!.risk, ToolRisk.destructive, reason: name);
      }
    });

    test(
      'available-tool roots include defaults and filter blank approvals',
      () {
        final appDocuments = p.join(sandbox.path, 'app-documents');
        final approved = p.join(sandbox.path, 'approved');

        final roots = BuiltInTools.storageAllowedRoots(
          workspaceRoot: ' $appDocuments ',
          userApprovedRoots: [' ', approved, '\t', approved],
        );

        expect(roots, [
          appDocuments,
          StorageAgentTools.defaultSharedRoot,
          approved,
        ]);
      },
    );

    test('fabricated or unsandboxed tools are not registered', () {
      final tools = BuiltInTools.all();
      final names = tools.map((tool) => tool.name).toSet();

      expect(names, isNot(contains('get_battery_status')));
      expect(names, isNot(contains('get_network_info')));
      expect(names, isNot(contains('share_text')));
      expect(names, isNot(contains('code_sandbox')));
      expect(names, isNot(contains('extract_text_from_file')));

      final risks = {for (final tool in tools) tool.name: tool.risk};
      expect(risks['get_clipboard'], ToolRisk.external);
      expect(risks['set_clipboard'], ToolRisk.external);
      expect(risks['web_search'], ToolRisk.external);
      expect(risks['generate_image'], ToolRisk.external);
      expect(risks['get_device_info'], ToolRisk.safe);
      expect(risks['format_markdown_document'], ToolRisk.safe);
    });

    test('tool switches remove the capabilities they advertise', () {
      final enabled = BuiltInTools.enabled(
        BuiltInTools.all(allowedRoots: [allowedRoot.path]),
        filesystem: false,
        webSearch: false,
        calculator: false,
      );
      final names = enabled.map((tool) => tool.name).toSet();

      expect(names, isNot(contains('read_file')));
      expect(names, isNot(contains('write_file')));
      expect(names, isNot(contains('web_search')));
      expect(names, isNot(contains('calculator')));
      expect(names, contains('get_device_info'));
    });
  });
}

Map<String, AgentTool> _toolsByName(List<String> allowedRoots) => {
  for (final tool in StorageAgentTools.tools(allowedRoots: allowedRoots))
    tool.name: tool,
};
