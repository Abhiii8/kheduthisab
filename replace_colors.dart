import 'dart:io';

void main() async {
  final directory = Directory('lib/screens');
  final files = directory.listSync().whereType<File>().where((f) => f.path.endsWith('.dart')).toList();

  final Map<String, String> replacements = {
    'const Color(0xFF1B4332)': 'AppTheme.primaryColor',
    'Color(0xFF1B4332)': 'AppTheme.primaryColor',
    'const Color(0xFF2D6A4F)': 'AppTheme.secondaryColor',
    'Color(0xFF2D6A4F)': 'AppTheme.secondaryColor',
    'const Color(0xFF40916C)': 'AppTheme.successColor',
    'Color(0xFF40916C)': 'AppTheme.successColor',
    'const Color(0xFF52B788)': 'AppTheme.accentLight',
    'Color(0xFF52B788)': 'AppTheme.accentLight',
    'const Color(0xFF081C15)': 'AppTheme.textPrimary',
    'Color(0xFF081C15)': 'AppTheme.textPrimary',
  };

  for (var file in files) {
    String content = await file.readAsString();
    bool changed = false;

    for (var entry in replacements.entries) {
      if (content.contains(entry.key)) {
        content = content.replaceAll(entry.key, entry.value);
        changed = true;
      }
    }

    // Add import if needed
    if (changed && !content.contains("import '../utils/app_theme.dart';")) {
      content = content.replaceFirst("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\nimport '../utils/app_theme.dart';");
    }

    if (changed) {
      await file.writeAsString(content);
      print('Updated ${file.path}');
    }
  }
}
