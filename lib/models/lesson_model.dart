class Lesson {
  final String id;
  final String title;
  final String type; // 'grammar', 'vocabulary', 'practice'
  final LessonContent content;
  
  Lesson({
    required this.id,
    required this.title,
    required this.type,
    required this.content,
  });
}

class LessonContent {
  final String title;
  final String? imageUrl;
  final List<LessonSection> sections;
  final List<LessonExample> examples;
  final List<LessonExercise>? exercises;
  
  LessonContent({
    required this.title,
    this.imageUrl,
    required this.sections,
    required this.examples,
    this.exercises,
  });
}

class LessonSection {
  final String heading;
  final String content;
  final List<String>? bulletPoints;
  
  LessonSection({
    required this.heading,
    required this.content,
    this.bulletPoints,
  });
}

class LessonExample {
  final String sentence;
  final String? translation;
  final bool? isCorrect; // Dùng cho ví dụ đúng/sai
  
  LessonExample({
    required this.sentence,
    this.translation,
    this.isCorrect,
  });
}

class LessonExercise {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String? explanation;
  
  LessonExercise({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.explanation,
  });
}