import 'dart:convert';
import 'dart:io';

import 'package:nous/features/agent/domain/agent_tool.dart';
import 'package:path/path.dart' as p;

/// Sandboxed storage tools for agent file system operations on mobile devices.
class StorageAgentTools {
  const StorageAgentTools._();

  /// Shared folder exposed through friendly `Download`/`Downloads` aliases.
  static const defaultSharedRoot = '/storage/emulated/0/Download/Nous';
  static const maxTextFileBytes = 512 * 1024;
  static const maxDirectoryEntries = 200;
  static const maxSearchEntries = 500;
  static const maxSearchResults = 50;
  static const maxBatchMoves = 100;

  static List<AgentTool> tools({required List<String> allowedRoots}) {
    final roots = _nonBlankRoots(allowedRoots);
    return [
      listFiles(roots),
      readFile(roots),
      writeFile(roots),
      createFolder(roots),
      deleteFile(roots),
      moveFile(roots),
      batchMoveFiles(roots),
      organizeDirectory(roots),
      searchFiles(roots),
    ];
  }

  /// Resolves friendly mobile-storage aliases into Nous's shared folder.
  static String _resolvePath(String rawPath) {
    var pathStr = rawPath.trim();
    if (pathStr.isEmpty ||
        pathStr == '.' ||
        pathStr == 'Download' ||
        pathStr == 'Downloads' ||
        pathStr == 'downloads') {
      return defaultSharedRoot;
    }
    if (pathStr == 'Documents' || pathStr == 'documents') {
      return '/storage/emulated/0/Documents';
    }
    if (pathStr.startsWith('~/')) {
      return pathStr.replaceFirst('~/', '/storage/emulated/0/');
    }
    if (pathStr.startsWith('Download/') || pathStr.startsWith('Downloads/')) {
      return pathStr.replaceFirst(
        RegExp(r'^Downloads?/'),
        '$defaultSharedRoot/',
      );
    }
    if (pathStr.startsWith('Documents/')) {
      return pathStr.replaceFirst(
        'Documents/',
        '/storage/emulated/0/Documents/',
      );
    }
    return pathStr;
  }

  static List<String> _nonBlankRoots(Iterable<String> roots) => roots
      .map((root) => root.trim())
      .where((root) => root.isNotEmpty)
      .toSet()
      .toList(growable: false);

  static Future<bool> _isAllowed(
    String targetPath,
    List<String> allowedRoots, {
    bool allowRoot = true,
  }) async {
    final roots = _nonBlankRoots(allowedRoots);
    if (roots.isEmpty) return false;

    final canonicalTarget = await _canonicalPath(targetPath);
    final canonicalRoots = <String>[];
    for (final root in roots) {
      canonicalRoots.add(await _canonicalPath(root));
    }
    if (!allowRoot && canonicalRoots.contains(canonicalTarget)) return false;

    for (final canonicalRoot in canonicalRoots) {
      if ((allowRoot && canonicalTarget == canonicalRoot) ||
          p.isWithin(canonicalRoot, canonicalTarget)) {
        return true;
      }
    }
    return false;
  }

  /// Resolves `.`/`..`, converts relative paths to absolute paths, and follows
  /// symlinks through the nearest existing ancestor. Following that ancestor
  /// also protects create/write destinations that do not exist yet.
  static Future<String> _canonicalPath(String rawPath) async {
    var candidate = p.canonicalize(p.absolute(rawPath));
    final missingSegments = <String>[];

    while (true) {
      final type = await FileSystemEntity.type(candidate, followLinks: true);
      if (type != FileSystemEntityType.notFound) {
        final resolved = switch (type) {
          FileSystemEntityType.directory => await Directory(
            candidate,
          ).resolveSymbolicLinks(),
          FileSystemEntityType.file => await File(
            candidate,
          ).resolveSymbolicLinks(),
          FileSystemEntityType.link => await Link(
            candidate,
          ).resolveSymbolicLinks(),
          _ => candidate,
        };
        return p.canonicalize(p.joinAll([resolved, ...missingSegments]));
      }

      final parent = p.dirname(candidate);
      if (parent == candidate) {
        return p.canonicalize(p.joinAll([candidate, ...missingSegments]));
      }
      missingSegments.insert(0, p.basename(candidate));
      candidate = parent;
    }
  }

  static AgentTool listFiles(List<String> allowedRoots) => AgentTool(
    name: 'list_files',
    description:
        'Lists names at the specified path and returns them to the active AI provider for this run.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'path': {
          'type': 'string',
          'description':
              'Directory path to list (e.g. "Downloads" or "$defaultSharedRoot").',
        },
      },
      'required': ['path'],
    },
    risk: ToolRisk.external,
    run: (args) async {
      final rawPath = args['path'] as String? ?? '';
      if (rawPath.trim().isEmpty) return 'Error: "path" is required.';
      final path = _resolvePath(rawPath);

      if (!await _isAllowed(path, allowedRoots)) {
        return 'Error: Access denied. Path "$path" is outside allowed root folders.';
      }
      final dir = Directory(path);
      if (!await dir.exists()) {
        return 'Directory "$path" does not exist.';
      }
      final entries = await dir
          .list(followLinks: false)
          .take(maxDirectoryEntries + 1)
          .toList();
      if (entries.isEmpty) return 'Directory "$path" is empty.';
      final buffer = StringBuffer('Contents of $path:\n');
      for (final entry in entries.take(maxDirectoryEntries)) {
        final isDir = entry is Directory;
        final name = p.basename(entry.path);
        buffer.writeln('${isDir ? "[DIR] " : "[FILE]"} $name');
      }
      if (entries.length > maxDirectoryEntries) {
        buffer.writeln('[TRUNCATED] More than $maxDirectoryEntries entries.');
      }
      return buffer.toString().trim();
    },
  );

  static AgentTool readFile(List<String> allowedRoots) => AgentTool(
    name: 'read_file',
    description:
        'Reads text from a file and returns its content to the active AI provider for this run.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'path': {'type': 'string', 'description': 'File path to read.'},
      },
      'required': ['path'],
    },
    risk: ToolRisk.external,
    run: (args) async {
      final rawPath = args['path'] as String? ?? '';
      if (rawPath.trim().isEmpty) return 'Error: "path" is required.';
      final path = _resolvePath(rawPath);

      if (!await _isAllowed(path, allowedRoots)) {
        return 'Error: Access denied. Path "$path" is outside allowed root folders.';
      }
      final file = File(path);
      if (!await file.exists()) {
        return 'Error: File "$path" does not exist.';
      }
      final bytes = <int>[];
      await for (final chunk in file.openRead(0, maxTextFileBytes + 1)) {
        bytes.addAll(chunk);
      }
      if (bytes.length > maxTextFileBytes) {
        return 'Error: File exceeds the $maxTextFileBytes byte read limit.';
      }
      try {
        return utf8.decode(bytes);
      } on FormatException {
        return 'Error: File is not valid UTF-8 text.';
      }
    },
  );

  static AgentTool writeFile(List<String> allowedRoots) => AgentTool(
    name: 'write_file',
    description:
        'Writes or overwrites text content to a file at the specified path (e.g. "Downloads/joke.txt"). Creates file if missing.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'path': {
          'type': 'string',
          'description': 'File path to write to (e.g. "Downloads/joke.txt").',
        },
        'content': {'type': 'string', 'description': 'Text content to write.'},
      },
      'required': ['path', 'content'],
    },
    risk: ToolRisk.destructive,
    run: (args) async {
      final rawPath = args['path'] as String? ?? '';
      if (rawPath.trim().isEmpty) return 'Error: "path" is required.';
      final path = _resolvePath(rawPath);
      final content = args['content'] as String? ?? '';
      if (content.length > maxTextFileBytes) {
        return 'Error: Content exceeds the $maxTextFileBytes character limit.';
      }

      if (!await _isAllowed(path, allowedRoots)) {
        return 'Error: Access denied. Path "$path" is outside allowed root folders.';
      }
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsString(content);
      return 'Successfully wrote ${content.length} characters to "$path".';
    },
  );

  static AgentTool createFolder(List<String> allowedRoots) => AgentTool(
    name: 'create_folder',
    description: 'Creates a new directory folder at the specified path.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'path': {
          'type': 'string',
          'description':
              'Directory path to create (e.g. "Downloads/MyFolder").',
        },
      },
      'required': ['path'],
    },
    risk: ToolRisk.destructive,
    run: (args) async {
      final rawPath = args['path'] as String? ?? '';
      if (rawPath.trim().isEmpty) return 'Error: "path" is required.';
      final path = _resolvePath(rawPath);

      if (!await _isAllowed(path, allowedRoots)) {
        return 'Error: Access denied. Path "$path" is outside allowed root folders.';
      }
      final dir = Directory(path);
      await dir.create(recursive: true);
      return 'Successfully created folder "$path".';
    },
  );

  static AgentTool deleteFile(List<String> allowedRoots) => AgentTool(
    name: 'delete_file',
    description: 'Deletes a file or directory at the specified path.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'path': {
          'type': 'string',
          'description': 'File or directory path to delete.',
        },
      },
      'required': ['path'],
    },
    risk: ToolRisk.destructive,
    run: (args) async {
      final rawPath = args['path'] as String? ?? '';
      if (rawPath.trim().isEmpty) return 'Error: "path" is required.';
      final path = _resolvePath(rawPath);

      if (!await _isAllowed(path, allowedRoots, allowRoot: false)) {
        return 'Error: Access denied. Path "$path" is outside allowed root folders.';
      }
      final type = await FileSystemEntity.type(path);
      if (type == FileSystemEntityType.notFound) {
        return 'Path "$path" does not exist.';
      }
      if (type == FileSystemEntityType.directory) {
        await Directory(path).delete(recursive: true);
      } else {
        await File(path).delete();
      }
      return 'Successfully deleted "$path".';
    },
  );

  static AgentTool moveFile(List<String> allowedRoots) => AgentTool(
    name: 'move_file',
    description:
        'Moves or renames a file/directory from source to destination.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'sourcePath': {'type': 'string', 'description': 'Original path.'},
        'destinationPath': {'type': 'string', 'description': 'New path.'},
      },
      'required': ['sourcePath', 'destinationPath'],
    },
    risk: ToolRisk.destructive,
    run: (args) async {
      final rawSrc = args['sourcePath'] as String? ?? '';
      final rawDst = args['destinationPath'] as String? ?? '';
      if (rawSrc.trim().isEmpty || rawDst.trim().isEmpty) {
        return 'Error: "sourcePath" and "destinationPath" are required.';
      }
      final src = _resolvePath(rawSrc);
      final dst = _resolvePath(rawDst);
      if (!await _isAllowed(src, allowedRoots, allowRoot: false) ||
          !await _isAllowed(dst, allowedRoots)) {
        return 'Error: Access denied. Both source and destination must be inside allowed root folders.';
      }
      final type = await FileSystemEntity.type(src);
      if (type == FileSystemEntityType.notFound) {
        return 'Source path "$src" does not exist.';
      }
      try {
        if (type == FileSystemEntityType.directory) {
          await Directory(dst).parent.create(recursive: true);
          await Directory(src).rename(dst);
        } else {
          final file = File(src);
          await File(dst).parent.create(recursive: true);
          try {
            await file.rename(dst);
          } catch (_) {
            // Fallback for cross-device partitions or permission boundaries
            await file.copy(dst);
            await file.delete();
          }
        }
        return 'Successfully moved "$src" to "$dst".';
      } catch (e) {
        return 'Failed to move "$src" to "$dst": $e';
      }
    },
  );

  static AgentTool batchMoveFiles(List<String> allowedRoots) => AgentTool(
    name: 'batch_move_files',
    description:
        'Moves multiple files or organizes a list of files into target directories in a single operation. '
        'Each item must specify "sourcePath" and "destinationPath".',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'moves': {
          'type': 'array',
          'description':
              'List of move operations with sourcePath and destinationPath.',
          'items': {
            'type': 'object',
            'properties': {
              'sourcePath': {'type': 'string'},
              'destinationPath': {'type': 'string'},
            },
            'required': ['sourcePath', 'destinationPath'],
          },
        },
      },
      'required': ['moves'],
    },
    risk: ToolRisk.destructive,
    run: (args) async {
      final movesRaw = args['moves'];
      if (movesRaw is! List || movesRaw.isEmpty) {
        return 'Error: "moves" list must contain at least one operation.';
      }
      if (movesRaw.length > maxBatchMoves) {
        return 'Error: A batch can contain at most $maxBatchMoves moves.';
      }
      var movedCount = 0;
      final errors = <String>[];

      for (final item in movesRaw) {
        if (item is! Map) continue;
        final rawSrc = item['sourcePath'] as String? ?? '';
        final rawDst = item['destinationPath'] as String? ?? '';
        if (rawSrc.trim().isEmpty || rawDst.trim().isEmpty) {
          errors.add('Missing sourcePath or destinationPath');
          continue;
        }
        final src = _resolvePath(rawSrc);
        final dst = _resolvePath(rawDst);
        if (!await _isAllowed(src, allowedRoots, allowRoot: false) ||
            !await _isAllowed(dst, allowedRoots)) {
          errors.add('Access denied for $src -> $dst');
          continue;
        }
        try {
          final type = await FileSystemEntity.type(src);
          if (type == FileSystemEntityType.notFound) {
            errors.add('Not found: $src');
            continue;
          }
          if (type == FileSystemEntityType.directory) {
            await Directory(dst).parent.create(recursive: true);
            await Directory(src).rename(dst);
          } else {
            final file = File(src);
            await File(dst).parent.create(recursive: true);
            try {
              await file.rename(dst);
            } catch (_) {
              await file.copy(dst);
              await file.delete();
            }
          }
          movedCount++;
        } catch (e) {
          errors.add('Error moving $src: $e');
        }
      }

      final buffer = StringBuffer('Successfully moved $movedCount file(s).');
      if (errors.isNotEmpty) {
        buffer.write('\nWarnings/Errors:\n• ${errors.join("\n• ")}');
      }
      return buffer.toString();
    },
  );

  static AgentTool organizeDirectory(List<String> allowedRoots) => AgentTool(
    name: 'organize_directory',
    description:
        'Automatically organizes and sorts all files in a directory into categorized subfolders '
        '(Documents, Images, Audio, Videos, Archives, Code, Others) based on file extensions.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'directory': {
          'type': 'string',
          'description':
              'Directory path to organize (e.g. "Downloads" or "$defaultSharedRoot").',
        },
      },
      'required': ['directory'],
    },
    risk: ToolRisk.destructive,
    run: (args) async {
      final rawPath = args['directory'] as String? ?? '';
      if (rawPath.trim().isEmpty) return 'Error: "directory" is required.';
      final dirPath = _resolvePath(rawPath);

      if (!await _isAllowed(dirPath, allowedRoots)) {
        return 'Error: Access denied. Path "$dirPath" is outside allowed root folders.';
      }
      final dir = Directory(dirPath);
      if (!await dir.exists()) return 'Directory "$dirPath" does not exist.';

      const extensionsToFolder = <String, String>{
        // Documents
        '.pdf': 'Documents',
        '.doc': 'Documents',
        '.docx': 'Documents',
        '.txt': 'Documents',
        '.xlsx': 'Documents',
        '.csv': 'Documents',
        '.pptx': 'Documents',
        '.epub': 'Documents',
        // Images
        '.jpg': 'Images',
        '.jpeg': 'Images',
        '.png': 'Images',
        '.gif': 'Images',
        '.webp': 'Images',
        '.svg': 'Images',
        // Media
        '.mp3': 'Audio',
        '.m4a': 'Audio',
        '.wav': 'Audio',
        '.mp4': 'Videos',
        '.mkv': 'Videos',
        '.mov': 'Videos',
        // Archives & Installers
        '.zip': 'Archives',
        '.rar': 'Archives',
        '.7z': 'Archives',
        '.tar': 'Archives',
        '.gz': 'Archives',
        '.apk': 'APKs',
        // Code & Data
        '.dart': 'Code',
        '.py': 'Code',
        '.js': 'Code',
        '.json': 'Code',
        '.html': 'Code',
      };

      var moved = 0;
      final categoriesUsed = <String>{};
      final entries = await dir
          .list(followLinks: false)
          .take(maxDirectoryEntries + 1)
          .toList();
      if (entries.length > maxDirectoryEntries) {
        return 'Error: Refusing to organize more than '
            '$maxDirectoryEntries entries at once.';
      }

      for (final entity in entries) {
        if (entity is! File) continue;
        final ext = p.extension(entity.path).toLowerCase();
        final category = extensionsToFolder[ext] ?? 'Others';
        final targetDir = p.join(dirPath, category);
        final targetPath = p.join(targetDir, p.basename(entity.path));

        try {
          await Directory(targetDir).create(recursive: true);
          try {
            await entity.rename(targetPath);
          } catch (_) {
            await entity.copy(targetPath);
            await entity.delete();
          }
          moved++;
          categoriesUsed.add(category);
        } catch (_) {}
      }

      if (moved == 0) return 'No unorganized files found in "$dirPath".';
      return 'Successfully organized $moved file(s) into subfolders: ${categoriesUsed.join(", ")}.';
    },
  );

  static AgentTool searchFiles(List<String> allowedRoots) => AgentTool(
    name: 'search_files',
    description:
        'Searches file names inside a directory and returns matches to the active AI provider for this run.',
    inputSchema: const {
      'type': 'object',
      'properties': {
        'directory': {
          'type': 'string',
          'description': 'Root directory to search (e.g. "Downloads").',
        },
        'query': {
          'type': 'string',
          'description': 'Filename substring or extension to match.',
        },
      },
      'required': ['directory', 'query'],
    },
    risk: ToolRisk.external,
    run: (args) async {
      final rawPath = args['directory'] as String? ?? '';
      if (rawPath.trim().isEmpty) return 'Error: "directory" is required.';
      final dirPath = _resolvePath(rawPath);
      final query = (args['query'] as String? ?? '').trim().toLowerCase();
      if (query.isEmpty) return 'Error: "query" is required.';

      if (!await _isAllowed(dirPath, allowedRoots)) {
        return 'Error: Access denied. Path "$dirPath" is outside allowed root folders.';
      }
      final dir = Directory(dirPath);
      if (!await dir.exists()) return 'Directory "$dirPath" does not exist.';
      final matches = <String>[];
      var scanned = 0;
      var truncated = false;
      await for (final entity in dir.list(
        recursive: true,
        followLinks: false,
      )) {
        scanned++;
        if (scanned > maxSearchEntries) {
          truncated = true;
          break;
        }
        final name = p.basename(entity.path);
        if (name.toLowerCase().contains(query)) {
          matches.add(entity.path);
          if (matches.length >= maxSearchResults) {
            truncated = true;
            break;
          }
        }
      }
      if (matches.isEmpty) return 'No files matched "$query" in "$dirPath".';
      final suffix = truncated ? '\n[TRUNCATED] Search limits reached.' : '';
      return 'Found ${matches.length} matching files:\n'
          '${matches.join("\n")}$suffix';
    },
  );
}
