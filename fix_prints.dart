import 'dart:io';

import 'package:flutter/foundation.dart';

void main() {
  final dir = Directory('lib');
  int totalFixed = 0;

  for (final entity in dir.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      final count = processFile(entity);
      if (count > 0) {
        totalFixed += count;
        if (kDebugMode) {
          print('Fixed $count print(s) in ${entity.path}');
        }
      }
    }
  }

  if (kDebugMode) {
    print('\nTotal files/prints fixed: $totalFixed');
  }
}

int processFile(File file) {
  final content = file.readAsStringSync();

  // Skip if no bare print( calls
  if (!content.contains('print(')) return 0;

  final lines = content.split('\n');
  final result = <String>[];
  var fixCount = 0;
  var i = 0;
  var needsFoundationImport = !content.contains("package:flutter/foundation.dart");
  var foundationImportAdded = false;

  while (i < lines.length) {
    final line = lines[i];
    final stripped = line.trimLeft();
    final indent = line.substring(0, line.length - stripped.length);

    // Add foundation import after the first import statement if needed
    if (needsFoundationImport && !foundationImportAdded &&
        stripped.startsWith('import ') && result.isNotEmpty) {
      // Check if next line is not an import to insert after last import
    }

    if (stripped.startsWith('print(')) {
      // Check if the previous meaningful line is already if (kDebugMode) {
      var j = result.length - 1;
      while (j >= 0 && result[j].trim().isEmpty) {
        j--;
      }
      final prevTrimmed = j >= 0 ? result[j].trim() : '';

      if (prevTrimmed == 'if (kDebugMode) {') {
        // Already wrapped
        result.add(line);
        i++;
        continue;
      }

      // Collect all lines of this print statement (until line ending with ;)
      final printLines = <String>[line];
      var currentLine = line;

      while (!currentLine.trimRight().endsWith(';') && i + 1 < lines.length) {
        i++;
        currentLine = lines[i];
        printLines.add(currentLine);
      }

      // Wrap in if (kDebugMode) { ... }
      result.add('${indent}if (kDebugMode) {');
      for (final pl in printLines) {
        result.add('  $pl'); // Add 2 extra spaces
      }
      result.add('$indent}');
      fixCount++;
      i++;
      continue;
    }

    result.add(line);
    i++;
  }

  if (fixCount == 0) return 0;

  var newContent = result.join('\n');

  // Ensure foundation.dart is imported
  if (needsFoundationImport) {
    // Add after first import line
    final importMatch = RegExp(r"^import '", multiLine: true).firstMatch(newContent);
    if (importMatch != null) {
      final insertPos = newContent.indexOf('\n', importMatch.start);
      if (insertPos != -1) {
        newContent = "${newContent.substring(0, insertPos + 1)}import 'package:flutter/foundation.dart';\n${newContent.substring(insertPos + 1)}";
      }
    }
  }

  file.writeAsStringSync(newContent);
  return fixCount;
}
