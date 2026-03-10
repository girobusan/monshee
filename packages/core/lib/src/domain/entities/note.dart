import 'package:equatable/equatable.dart';
import 'link.dart';
import '../../data/models/note_model.dart';

/// Доменная сущность, которая содержит все данные заметки
/// включая вычисляемые поля и ссылки
class Note extends Equatable {
  // Основные поля (из NoteModel)
  final String id;
  final String path;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic> frontmatter;
  final List<String> tags;
  final String content;
  
  // Вычисляемые поля (из индекса ссылок)
  final List<Link> outgoingLinks;  // ссылки из этой заметки
  final List<Link> incomingLinks;  // обратные ссылки (кто ссылается на эту заметку)
  
  // Дополнительные метаданные
  // final bool hasOutdatedLinks; // есть ли битые ссылки?
  final int wordCount;
  final String excerpt; // превью текста

  const Note({
    required this.id,
    required this.path,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.frontmatter,
    required this.tags,
    required this.content,
    required this.outgoingLinks,
    required this.incomingLinks,
    // required this.hasOutdatedLinks,
    required this.wordCount,
    required this.excerpt,
  });

  /// Фабрика для создания Entity из Model + данные о ссылках
  factory Note.fromModel(
    NoteModel model, {
    required List<Link> outgoingLinks,
    required List<Link> incomingLinks,
  }) {
    final title = model.extractTitle();
    final tags = model.extractTags();
    
    return Note(
      id: model.id,
      path: model.path,
      title: title,
      createdAt: _extractCreatedAt(model.frontmatter, model.lastModified),
      updatedAt: model.lastModified,
      frontmatter: model.frontmatter,
      tags: tags,
      content: model.content,
      outgoingLinks: outgoingLinks,
      incomingLinks: incomingLinks,
      // hasOutdatedLinks: outgoingLinks.any((link) => link.isBroken),
      wordCount: _countWords(model.content),
      excerpt: _generateExcerpt(model.content),
    );
  }

  static DateTime _extractCreatedAt(Map<String, dynamic> frontmatter, DateTime fallback) {
    if (frontmatter.containsKey('created')) {
      // Парсинг даты из frontmatter
      try {
        return DateTime.parse(frontmatter['created'].toString());
      } catch (_) {}
    }
    return fallback;
  }

  static int _countWords(String text) {
    return text.split(RegExp(r'\s+')).length;
  }

  static String _generateExcerpt(String text, {int length = 200}) {
    if (text.length <= length) return text;
    return '${text.substring(0, length)}...';
  }

  Note copyWith({
    String? content,
    DateTime? updatedAt,
    List<Link>? outgoingLinks,
    List<Link>? incomingLinks,
    bool? hasOutdatedLinks,
  }) {
    return Note(
      id: id,
      path: path,
      title: title,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      frontmatter: frontmatter,
      tags: tags,
      content: content ?? this.content,
      outgoingLinks: outgoingLinks ?? this.outgoingLinks,
      incomingLinks: incomingLinks ?? this.incomingLinks,
      // hasOutdatedLinks: hasOutdatedLinks ?? this.hasOutdatedLinks,
      wordCount: content != null ? _countWords(content) : wordCount,
      excerpt: content != null ? _generateExcerpt(content) : excerpt,
    );
  }

  @override
  List<Object?> get props => [id, path, updatedAt];
}
