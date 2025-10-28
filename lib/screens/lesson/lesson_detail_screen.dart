import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';
import '../../models/lesson_model.dart';
import '../../data/lessons/grammar_lessons.dart';
import '../../data/lessons/vocabulary_lessons.dart';
import '../../data/lessons/practice_lessons.dart';
import '../../services/progress_service.dart';

class LessonDetailScreen extends StatelessWidget {
  final String lessonId;
  final String? topicId;
  final String? roadmapId;  // ✅ Thêm
  final String? moduleId;   // ✅ Thêm

  const LessonDetailScreen({
    super.key,
    required this.lessonId,
    this.topicId,
    this.roadmapId,  // ✅ Thêm
    this.moduleId,   // ✅ Thêm
  });

  @override
  Widget build(BuildContext context) {
    final lesson = GrammarLessons.getLessonById(lessonId) ?? 
                   VocabularyLessons.getLessonById(lessonId) ??
                   PracticeLessons.getLessonById(lessonId);

    if (lesson == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Lỗi'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Không tìm thấy bài học'),
        ),
      );
    }

    // Nếu là bài practice, chuyển thẳng sang bài tập
    if (lesson.type == 'practice' && 
        lesson.content.exercises != null && 
        lesson.content.exercises!.isNotEmpty) {
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ExerciseScreen(
              exercises: lesson.content.exercises!,
              lessonTitle: lesson.title,
              topicId: topicId,
              roadmapId: roadmapId,  // ✅ Truyền
              moduleId: moduleId,    // ✅ Truyền
            ),
          ),
        );
      });
      
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(lesson.title),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          lesson.title,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.content.title,
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Nội dung
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sections
                  ...lesson.content.sections.map((section) => _buildSection(section)),

                  const SizedBox(height: 24),

                  // Examples
                  if (lesson.content.examples.isNotEmpty) ...[
                    _buildSectionTitle('📝 Ví dụ'),
                    const SizedBox(height: 12),
                    ...lesson.content.examples.map((example) => _buildExample(example)),
                  ],

                  // Exercises
                  if (lesson.content.exercises != null && lesson.content.exercises!.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    _buildSectionTitle('✏️ Bài tập'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ExerciseScreen(
                              exercises: lesson.content.exercises!,
                              lessonTitle: lesson.title,
                              topicId: topicId,
                              roadmapId: roadmapId,  // ✅ Truyền
                              moduleId: moduleId,    // ✅ Truyền
                            ),
                          ),
                        );
                        
                        if (result == true && context.mounted) {
                          Navigator.pop(context, true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.quiz),
                          const SizedBox(width: 8),
                          Text(
                            'Làm bài tập (${lesson.content.exercises!.length} câu)',
                            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  // Nút đánh dấu hoàn thành (nếu không có bài tập)
                  if (lesson.content.exercises == null || lesson.content.exercises!.isEmpty) ...[
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (topicId != null && roadmapId != null && moduleId != null) {
                            await ProgressService.markTopicComplete(
                              topicId: topicId!,
                              roadmapId: roadmapId!,   // ✅ Thêm
                              moduleId: moduleId!,     // ✅ Thêm
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✅ Đã đánh dấu hoàn thành!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              Navigator.pop(context, true);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_circle),
                            const SizedBox(width: 8),
                            Text(
                              'Đánh dấu hoàn thành',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildSection(LessonSection section) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.heading,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            section.content,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: AppColors.textPrimary,
              height: 1.6,
            ),
          ),
          if (section.bulletPoints != null) ...[
            const SizedBox(height: 12),
            ...section.bulletPoints!.map((point) => Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(fontSize: 20, color: AppColors.primary)),
                  Expanded(
                    child: Text(
                      point,
                      style: GoogleFonts.inter(fontSize: 14, height: 1.5),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildExample(LessonExample example) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: example.isCorrect == false 
            ? Colors.red.shade50 
            : Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: example.isCorrect == false 
              ? Colors.red.shade200 
              : Colors.green.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            example.sentence,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (example.translation != null) ...[
            const SizedBox(height: 4),
            Text(
              example.translation!,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ExerciseScreen - cập nhật method _showResult
class ExerciseScreen extends StatefulWidget {
  final List<LessonExercise> exercises;
  final String lessonTitle;
  final String? topicId;
  final String? roadmapId;  // ✅ Thêm
  final String? moduleId;   // ✅ Thêm

  const ExerciseScreen({
    super.key,
    required this.exercises,
    required this.lessonTitle,
    this.topicId,
    this.roadmapId,  // ✅ Thêm
    this.moduleId,   // ✅ Thêm
  });

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  int _currentIndex = 0;
  int? _selectedAnswer;
  bool _showExplanation = false;
  int _correctCount = 0;

  void _submitAnswer() {
    if (_selectedAnswer == null) return;

    setState(() {
      _showExplanation = true;
      if (_selectedAnswer == widget.exercises[_currentIndex].correctAnswer) {
        _correctCount++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < widget.exercises.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _showExplanation = false;
      });
    } else {
      _showResult();
    }
  }

  void _showResult() async {
    final passScore = (widget.exercises.length * 0.7).ceil();
    final isPassed = _correctCount >= passScore;
    final scorePercent = (_correctCount / widget.exercises.length * 100).round();
    
    // ✅ Lưu progress với đầy đủ thông tin
    if (isPassed && 
        widget.topicId != null && 
        widget.roadmapId != null && 
        widget.moduleId != null) {
      await ProgressService.markTopicComplete(
        topicId: widget.topicId!,
        roadmapId: widget.roadmapId!,
        moduleId: widget.moduleId!,
        score: scorePercent,  // ✅ Lưu điểm số
      );
    }
    
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(isPassed ? '🎉 Xuất sắc!' : '💪 Cố gắng thêm nhé!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Bạn đã trả lời đúng $_correctCount/${widget.exercises.length} câu!',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              'Điểm: $scorePercent%',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isPassed ? Colors.green : Colors.orange,
              ),
            ),
            if (isPassed) ...[
              const SizedBox(height: 12),
              Text(
                '✅ Bài học đã được đánh dấu hoàn thành!',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (!isPassed)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _currentIndex = 0;
                  _selectedAnswer = null;
                  _showExplanation = false;
                  _correctCount = 0;
                });
              },
              child: const Text('Làm lại'),
            ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, isPassed);
            },
            child: Text(isPassed ? 'Hoàn thành' : 'Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercises[_currentIndex];
    final isCorrect = _selectedAnswer == exercise.correctAnswer;

    return Scaffold(
      appBar: AppBar(
        title: Text('Bài tập: ${widget.lessonTitle}'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress
            Text(
              'Câu ${_currentIndex + 1}/${widget.exercises.length}',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (_currentIndex + 1) / widget.exercises.length,
              backgroundColor: AppColors.primary.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation(AppColors.primary),
            ),
            
            const SizedBox(height: 32),

            // Question
            Text(
              exercise.question,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 24),

            // Options
            ...exercise.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final isSelected = _selectedAnswer == index;
              
              Color? backgroundColor;
              Color? borderColor;
              
              if (_showExplanation) {
                if (index == exercise.correctAnswer) {
                  backgroundColor = Colors.green.shade50;
                  borderColor = Colors.green;
                } else if (isSelected) {
                  backgroundColor = Colors.red.shade50;
                  borderColor = Colors.red;
                }
              } else if (isSelected) {
                backgroundColor = AppColors.primary.withOpacity(0.1);
                borderColor = AppColors.primary;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _showExplanation ? null : () {
                      setState(() {
                        _selectedAnswer = index;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: backgroundColor ?? Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: borderColor ?? Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: borderColor ?? Colors.grey.shade300,
                            ),
                            child: Center(
                              child: Text(
                                String.fromCharCode(65 + index),
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option,
                              style: GoogleFonts.inter(fontSize: 15),
                            ),
                          ),
                          if (_showExplanation && index == exercise.correctAnswer)
                            const Icon(Icons.check_circle, color: Colors.green),
                          if (_showExplanation && isSelected && !isCorrect)
                            const Icon(Icons.cancel, color: Colors.red),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 16),

            // Explanation
            if (_showExplanation && exercise.explanation != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Giải thích:',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      exercise.explanation!,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.blue.shade900,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

            const Spacer(),

            // Buttons
            if (!_showExplanation)
              ElevatedButton(
                onPressed: _selectedAnswer == null ? null : _submitAnswer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  'Kiểm tra',
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              )
            else
              ElevatedButton(
                onPressed: _nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  _currentIndex < widget.exercises.length - 1 ? 'Câu tiếp' : 'Xem kết quả',
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }
}