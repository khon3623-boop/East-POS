import 'dart:io';

void main() {
  final dir = Directory('lib');
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  final patterns = [
    RegExp(r'const\s+(Icon\([^)]*AppTheme\.[a-zA-Z0-9_]+[^)]*\))'),
    RegExp(r'const\s+(BorderSide\([^)]*AppTheme\.[a-zA-Z0-9_]+[^)]*\))'),
    RegExp(r'const\s+(Divider\([^)]*AppTheme\.[a-zA-Z0-9_]+[^)]*\))'),
    RegExp(r'const\s+(AlwaysStoppedAnimation<Color>\([^)]*AppTheme\.[a-zA-Z0-9_]+[^)]*\))'),
    RegExp(r'const\s+(IconThemeData\([^)]*AppTheme\.[a-zA-Z0-9_]+[^)]*\))'),
  ];
  
  for (var file in files) {
    var content = file.readAsStringSync();
    var orig = content;
    
    for (var p in patterns) {
      content = content.replaceAllMapped(p, (match) => match.group(1)!);
    }
    
    if (orig != content) {
      file.writeAsStringSync(content);
      print('Fixed ${file.path}');
    }
  }
}
