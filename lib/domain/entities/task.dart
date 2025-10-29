import 'package:equatable/equatable.dart';

class Task extends Equatable {
  final String id; // uuid
  final String title;
  final String description;
  final String? dueDateIso; // nullable ISO string
  final bool completed;
  final String? attachmentPath; // local path or remote url
  final String updatedAt; // ISO timestamp UTC
  final bool deleted; // soft delete marker

  const Task({
    required this.id,
    required this.title,
    required this.description,
    this.dueDateIso,
    this.completed = false,
    this.attachmentPath,
    required this.updatedAt,
    this.deleted = false,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    dueDateIso,
    completed,
    attachmentPath,
    updatedAt,
    deleted,
  ];

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? dueDateIso,
    bool? completed,
    String? attachmentPath,
    String? updatedAt,
    bool? deleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDateIso: dueDateIso ?? this.dueDateIso,
      completed: completed ?? this.completed,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDateIso': dueDateIso,
      'completed': completed ? 1 : 0,
      'attachmentPath': attachmentPath,
      'updatedAt': updatedAt,
      'deleted': deleted ? 1 : 0,
    };
  }

  static Task fromMap(Map<String, dynamic> m) {
    return Task(
      id: m['id'],
      title: m['title'],
      description: m['description'],
      dueDateIso: m['dueDateIso'],
      completed: (m['completed'] == 1),
      attachmentPath: m['attachmentPath'],
      updatedAt: m['updatedAt'],
      deleted: (m['deleted'] == 1),
    );
  }
}
