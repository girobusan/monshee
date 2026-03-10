import 'package:equatable/equatable.dart';

/// Тип ссылки - enum живет рядом с сущностью, которой он принадлежит
enum LinkType {
  internal,   // [[note]] или [text](note.md)
  external,   // https://...
  image,      // ![alt](image.png)
  asset,      // [file.pdf](assets/file.pdf)
  broken;     // битая ссылка
  
  bool get isInternal => this == LinkType.internal;
  bool get isBroken => this == LinkType.broken;
}

/// Статус ссылки - еще один пример enum для конкретной сущности
enum LinkStatus {
  valid,      // ссылка работает
  orphaned,   // целевой файл существует, но ID не совпадает
  missing,    // файл не найден
  ambiguous;  // несколько файлов с таким именем
}

/// Доменная сущность Ссылки
class Link extends Equatable {
  final String id; // уникальный ID ссылки (можно генерировать)
  final String sourceNoteId;
  final String? targetNoteId; // может быть null для внешних ссылок
  final String targetPath; // оригинальная ссылка из markdown
  final LinkType type;
  final LinkStatus status;
  final int position; // позиция в тексте для сортировки
  final String context; // небольшой контекст вокруг ссылки

  const Link({
    required this.id,
    required this.sourceNoteId,
    this.targetNoteId,
    required this.targetPath,
    required this.type,
    required this.status,
    required this.position,
    required this.context,
  });

  /// Фабрика для создания битой ссылки
  factory Link.broken({
    required String sourceNoteId,
    required String targetPath,
    required int position,
    required String context,
  }) {
    return Link(
      id: _generateId(sourceNoteId, targetPath, position),
      sourceNoteId: sourceNoteId,
      targetNoteId: null,
      targetPath: targetPath,
      type: LinkType.broken,
      status: LinkStatus.missing,
      position: position,
      context: context,
    );
  }

  static String _generateId(String sourceId, String target, int pos) {
    return '$sourceId:$target:$pos';
  }

  Link copyWith({LinkStatus? status, String? targetNoteId}) {
    return Link(
      id: id,
      sourceNoteId: sourceNoteId,
      targetNoteId: targetNoteId ?? this.targetNoteId,
      targetPath: targetPath,
      type: type,
      status: status ?? this.status,
      position: position,
      context: context,
    );
  }

  @override
  List<Object?> get props => [id, sourceNoteId, targetNoteId, targetPath, position];
}
