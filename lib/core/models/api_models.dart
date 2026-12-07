/// Modelo de curso para el catálogo.
class CourseModel {
  final String id;
  final String slug;
  final int version;
  final String title;
  final String description;
  final String language;
  final String status;

  CourseModel({
    required this.id,
    required this.slug,
    required this.version,
    required this.title,
    required this.description,
    required this.language,
    required this.status,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] as String,
      slug: json['slug'] as String,
      version: json['version'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      language: json['language'] as String? ?? 'es',
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'version': version,
        'title': title,
        'description': description,
        'language': language,
        'status': status,
      };
}

/// Modelo de unidad.
class UnitModel {
  final String id;
  final String courseId;
  final int position;
  final String title;

  UnitModel({
    required this.id,
    required this.courseId,
    required this.position,
    required this.title,
  });

  factory UnitModel.fromJson(Map<String, dynamic> json) {
    return UnitModel(
      id: json['id'] as String,
      courseId: json['course_id'] as String,
      position: json['position'] as int,
      title: json['title'] as String,
    );
  }
}

/// Modelo de lección (teoría sin respuestas).
class LessonModel {
  final String id;
  final String unitId;
  final int position;
  final String title;
  final String theory;
  final int questionCount;

  LessonModel({
    required this.id,
    required this.unitId,
    required this.position,
    required this.title,
    required this.theory,
    required this.questionCount,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    return LessonModel(
      id: json['id'] as String,
      unitId: json['unit_id'] as String,
      position: json['position'] as int,
      title: json['title'] as String,
      theory: json['theory'] as String,
      questionCount: json['question_count'] as int,
    );
  }
}

/// Modelo de pregunta pública (sin answer_key).
class QuestionModel {
  final String id;
  final String type;
  final String? prompt;
  final String? code;
  final Map<String, dynamic> payload;
  final String? explanation; // solo después de responder

  QuestionModel({
    required this.id,
    required this.type,
    this.prompt,
    this.code,
    required this.payload,
    this.explanation,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      type: json['type'] as String,
      prompt: json['prompt'] as String?,
      code: json['code'] as String?,
      payload: (json['payload'] as Map<String, dynamic>?) ?? {},
      explanation: json['explanation'] as String?,
    );
  }
}

/// Modelo de intento activo.
class AttemptModel {
  final String id;
  final String lessonId;
  final String mode;
  final String status;
  final List<QuestionModel> questions;
  final int lives;

  AttemptModel({
    required this.id,
    required this.lessonId,
    required this.mode,
    required this.status,
    required this.questions,
    required this.lives,
  });

  factory AttemptModel.fromJson(Map<String, dynamic> json) {
    return AttemptModel(
      id: json['attempt_id'] as String,
      lessonId: json['lesson_id'] as String? ?? '',
      mode: json['mode'] as String? ?? 'lesson',
      status: json['status'] as String,
      questions: (json['questions'] as List<dynamic>?)
              ?.map((q) => QuestionModel.fromJson(q as Map<String, dynamic>))
              .toList() ??
          [],
      lives: json['lives'] as int? ?? 5,
    );
  }
}

/// Modelo de estadísticas de gamificación.
class StatsModel {
  final int xp;
  final int lives;
  final String level;
  final int streak;
  final int coins;
  final DateTime? nextLifeAt;

  StatsModel({
    required this.xp,
    required this.lives,
    required this.level,
    required this.streak,
    required this.coins,
    this.nextLifeAt,
  });

  factory StatsModel.fromJson(Map<String, dynamic> json) {
    return StatsModel(
      xp: _apiInt(json['xp']),
      lives: _apiInt(json['lives']),
      level: json['level'] as String,
      streak: _apiInt(json['streak']),
      coins: _apiInt(json['coins']),
      nextLifeAt: json['next_life_at'] != null
          ? DateTime.parse(json['next_life_at'] as String)
          : null,
    );
  }
}

int _apiInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

/// Modelo de nota.
class NoteModel {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
      };
}

/// Modelo de concepto de biblioteca.
class ConceptModel {
  final String id;
  final String courseId;
  final String title;
  final String definition;
  final String? example;

  ConceptModel({
    required this.id,
    required this.courseId,
    required this.title,
    required this.definition,
    this.example,
  });

  factory ConceptModel.fromJson(Map<String, dynamic> json) {
    return ConceptModel(
      id: json['id'] as String,
      courseId: json['course_id'] as String,
      title: json['title'] as String,
      definition: json['definition'] as String,
      example: json['example'] as String?,
    );
  }
}
