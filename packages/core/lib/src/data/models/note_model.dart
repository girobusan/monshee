import 'package:equatable/equatable.dart';
import 'package:yaml/yaml.dart';
// import '../../domain/entities/note.dart';

/// Модель, представляющая файл на диске
/// Содержит только то, что физически есть в файле
class NoteModel extends Equatable {
  final String path; // путь к файлу
  final String rawContent; // полное содержимое файла
  final Map<String, dynamic> frontmatter; // распарсенный frontmatter
  final String content; // содержимое без frontmatter
  final DateTime lastModified; // из файловой системы

  const NoteModel({
    required this.path,
    required this.rawContent,
    required this.frontmatter,
    required this.content,
    required this.lastModified,
  });

  /// Парсит файл в NoteModel
  factory NoteModel.fromFile(String path, String content, DateTime lastModified) {
    // Парсинг frontmatter (отделяем --- ... ---)
    final frontmatter = <String, dynamic>{};
    String mainContent = content;
    
    if (content.startsWith('---')) {
      final endOfFrontmatter = content.indexOf('---', 3);
      if (endOfFrontmatter != -1) {
        final yamlString = content.substring(3, endOfFrontmatter).trim();
        mainContent = content.substring(endOfFrontmatter + 3).trim();
        
        try {
          final yaml = loadYaml(yamlString);
          if (yaml is Map) {
            frontmatter.addAll(yaml.map((key, value) => MapEntry(key.toString(), value)));
          }
        } catch (e) {
          // Ошибка парсинга YAML - просто игнорируем
        }
      }
    }

    return NoteModel(
      path: path,
      rawContent: content,
      frontmatter: frontmatter,
      content: mainContent,
      lastModified: lastModified,
    );
  }

  /// Извлекает ID из frontmatter или генерирует новый
  String get id => frontmatter['uid'] ?? _generateIdFromPath();

  String _generateIdFromPath() {
    // Генерируем ID на основе пути, но это временно
    // В идеале - UUID, который потом запишется в файл
    return path.split('/').last.replaceAll('.md', '');
  }

  /// Извлекает заголовок из frontmatter или первого заголовка
  String extractTitle() {
    if (frontmatter.containsKey('title')) {
      return frontmatter['title'].toString();
    }
    
    // Ищем первый заголовок # в content
    final lines = content.split('\n');
    for (final line in lines) {
      if (line.startsWith('# ')) {
        return line.substring(2).trim();
      }
    }
    
    // Иначе используем имя файла
    return path.split('/').last.replaceAll('.md', '');
  }

  /// Извлекает теги из frontmatter
  List<String> extractTags() {
    if (frontmatter.containsKey('tags')) {
      final tags = frontmatter['tags'];
      if (tags is List) {
        return tags.map((t) => t.toString()).toList();
      }
      if (tags is String) {
        return tags.split(',').map((t) => t.trim()).toList();
      }
    }
    return [];
  }

  @override
  List<Object?> get props => [path, lastModified];
}
