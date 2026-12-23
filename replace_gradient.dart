import 'dart:io';

void main() {
  final dir = Directory('lib/screens');
  final pattern = RegExp(
    r'gradient:\s*const?\s*LinearGradient\(\s*begin:\s*Alignment\.topLeft,\s*end:\s*Alignment\.bottomRight,\s*colors:\s*\[\s*AppTheme\.primaryColor,\s*AppTheme\.secondaryColor,?\s*\],\s*\)',
    multiLine: true,
  );
  final pattern2 = RegExp(
    r'gradient:\s*LinearGradient\(\s*begin:\s*Alignment\.topLeft,\s*end:\s*Alignment\.bottomRight,\s*colors:\s*\[\s*AppTheme\.primaryColor,\s*AppTheme\.secondaryColor,?\s*\],\s*\)',
    multiLine: true,
  );

  int changed = 0;
  for (final file in dir.listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart')) continue;
    
    var content = file.readAsStringSync();
    if (content.contains('AppTheme.secondaryColor') && content.contains('LinearGradient')) {
      bool matched = false;
      if (pattern.hasMatch(content)) {
        content = content.replaceAll(pattern, 'gradient: AppTheme.primaryGradient');
        matched = true;
      }
      if (pattern2.hasMatch(content)) {
        content = content.replaceAll(pattern2, 'gradient: AppTheme.primaryGradient');
        matched = true;
      }
      if (matched) {
        file.writeAsStringSync(content);
        print('Updated \${file.path}');
        changed++;
      }
    }
  }
  print('Total files changed: \$changed');
}
