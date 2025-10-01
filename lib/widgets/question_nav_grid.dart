// question_navigator_grid.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum QuestionStatus {
  unanswered,    // Chưa trả lời - màu xám
  answered,      // Đã chọn đáp án - màu xanh biển  
  correct,       // Làm đúng (sau khi nộp) - màu xanh lá
  incorrect,     // Làm sai (sau khi nộp) - màu đỏ
  flagged,       // Đánh dấu review - màu vàng
}

class QuestionState {
  final int questionNumber;
  final int part;
  final String? selectedAnswer;
  final String? correctAnswer;
  final QuestionStatus status;
  final bool isFlagged;
  
  const QuestionState({
    required this.questionNumber,
    required this.part,
    this.selectedAnswer,
    this.correctAnswer,
    this.status = QuestionStatus.unanswered,
    this.isFlagged = false,
  });

  QuestionState copyWith({
    String? selectedAnswer,
    String? correctAnswer,
    QuestionStatus? status,
    bool? isFlagged,
  }) {
    return QuestionState(
      questionNumber: questionNumber,
      part: part,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      status: status ?? this.status,
      isFlagged: isFlagged ?? this.isFlagged,
    );
  }
}

class QuestionNavigatorGrid extends StatefulWidget {
  final List<QuestionState> questions;
  final int currentQuestionIndex;
  final Function(int) onQuestionTap;
  final bool isTestCompleted;
  
  const QuestionNavigatorGrid({
    Key? key,
    required this.questions,
    required this.currentQuestionIndex,
    required this.onQuestionTap,
    this.isTestCompleted = false,
  }) : super(key: key);

  @override
  State<QuestionNavigatorGrid> createState() => _QuestionNavigatorGridState();
}

class _QuestionNavigatorGridState extends State<QuestionNavigatorGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(QuestionNavigatorGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentQuestionIndex != oldWidget.currentQuestionIndex) {
      _scrollToCurrentQuestion();
    }
  }

  void _scrollToCurrentQuestion() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        // Calculate approximate position
        final itemHeight = 60.0; // Height of each part section
        final currentPart = widget.questions[widget.currentQuestionIndex].part;
        final scrollOffset = (currentPart - 1) * itemHeight;
        
        _scrollController.animateTo(
          scrollOffset,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with stats
        _buildHeader(),
        
        // Questions grid
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildPartSections(),
            ),
          ),
        ),
        
        // Legend
        _buildLegend(),
      ],
    );
  }

  Widget _buildHeader() {
    final answeredCount = widget.questions
        .where((q) => q.status == QuestionStatus.answered || 
                     q.status == QuestionStatus.correct || 
                     q.status == QuestionStatus.incorrect)
        .length;
    
    final flaggedCount = widget.questions.where((q) => q.isFlagged).length;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Danh sách câu hỏi',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Câu hiện tại: ${widget.currentQuestionIndex + 1}/200',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Đã trả lời: $answeredCount/200',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2196F3),
                ),
              ),
              if (flaggedCount > 0) ...[
                SizedBox(height: 2),
                Text(
                  'Đánh dấu: $flaggedCount',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFF9800),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPartSections() {
    final List<Widget> sections = [];
    
    // Part 1: Questions 1-6
    sections.add(_buildPartSection(
      partNumber: 1,
      partName: 'Part 1',
      description: 'Photograph Description',
      questions: widget.questions.sublist(0, 6),
      startIndex: 0,
    ));
    
    // Part 2: Questions 7-31
    sections.add(_buildPartSection(
      partNumber: 2,
      partName: 'Part 2', 
      description: 'Question-Response',
      questions: widget.questions.sublist(6, 31),
      startIndex: 6,
    ));
    
    // Part 3: Questions 32-70
    sections.add(_buildPartSection(
      partNumber: 3,
      partName: 'Part 3',
      description: 'Short Conversations',
      questions: widget.questions.sublist(31, 70),
      startIndex: 31,
    ));
    
    // Part 4: Questions 71-100
    sections.add(_buildPartSection(
      partNumber: 4,
      partName: 'Part 4',
      description: 'Short Talks',
      questions: widget.questions.sublist(70, 100),
      startIndex: 70,
    ));
    
    // Part 5: Questions 101-130
    sections.add(_buildPartSection(
      partNumber: 5,
      partName: 'Part 5',
      description: 'Incomplete Sentences',
      questions: widget.questions.sublist(100, 130),
      startIndex: 100,
    ));
    
    // Part 6: Questions 131-146
    sections.add(_buildPartSection(
      partNumber: 6,
      partName: 'Part 6',
      description: 'Text Completion',
      questions: widget.questions.sublist(130, 146),
      startIndex: 130,
    ));
    
    // Part 7: Questions 147-200
    sections.add(_buildPartSection(
      partNumber: 7,
      partName: 'Part 7',
      description: 'Reading Comprehension',
      questions: widget.questions.sublist(146, 200),
      startIndex: 146,
    ));
    
    return sections;
  }

  Widget _buildPartSection({
    required int partNumber,
    required String partName,
    required String description,
    required List<QuestionState> questions,
    required int startIndex,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Part header
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getPartColor(partNumber).withOpacity(0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getPartColor(partNumber),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    partName,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: _getPartColor(partNumber),
                    ),
                  ),
                ),
                Text(
                  '${questions.length} câu',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // Questions grid
          Padding(
            padding: EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: questions.asMap().entries.map((entry) {
                final index = entry.key;
                final question = entry.value;
                final globalIndex = startIndex + index;
                
                return _buildQuestionCircle(question, globalIndex);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCircle(QuestionState question, int globalIndex) {
    final isCurrentQuestion = globalIndex == widget.currentQuestionIndex;
    
    Color backgroundColor = _getQuestionColor(question);
    Color textColor = _getTextColor(question);
    Color borderColor = isCurrentQuestion ? Color(0xFF1976D2) : Colors.transparent;
    
    return GestureDetector(
      onTap: () => widget.onQuestionTap(globalIndex),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: Border.all(
            color: borderColor,
            width: isCurrentQuestion ? 2 : 0,
          ),
          boxShadow: isCurrentQuestion ? [
            BoxShadow(
              color: Color(0xFF1976D2).withOpacity(0.3),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ] : null,
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                '${question.questionNumber}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            if (question.isFlagged)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Color(0xFFFF9800),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getQuestionColor(QuestionState question) {
    switch (question.status) {
      case QuestionStatus.unanswered:
        return Colors.grey[300]!;
      case QuestionStatus.answered:
        return Color(0xFF2196F3);
      case QuestionStatus.correct:
        return Color(0xFF4CAF50);
      case QuestionStatus.incorrect:
        return Color(0xFFE53935);
      case QuestionStatus.flagged:
        return Color(0xFFFF9800);
    }
  }

  Color _getTextColor(QuestionState question) {
    switch (question.status) {
      case QuestionStatus.unanswered:
        return Colors.grey[700]!;
      case QuestionStatus.answered:
      case QuestionStatus.correct:
      case QuestionStatus.incorrect:
      case QuestionStatus.flagged:
        return Colors.white;
    }
  }

  Color _getPartColor(int partNumber) {
    switch (partNumber) {
      case 1:
        return Color(0xFF4CAF50);
      case 2:
        return Color(0xFF2196F3);
      case 3:
        return Color(0xFFFF9800);
      case 4:
        return Color(0xFF9C27B0);
      case 5:
        return Color(0xFFE91E63);
      case 6:
        return Color(0xFF00BCD4);
      case 7:
        return Color(0xFF795548);
      default:
        return Color(0xFF607D8B);
    }
  }

  Widget _buildLegend() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chú thích',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildLegendItem(
                color: Colors.grey[300]!,
                textColor: Colors.grey[700]!,
                label: 'Chưa trả lời',
              ),
              if (!widget.isTestCompleted)
                _buildLegendItem(
                  color: Color(0xFF2196F3),
                  textColor: Colors.white,
                  label: 'Đã trả lời',
                ),
              if (widget.isTestCompleted) ...[
                _buildLegendItem(
                  color: Color(0xFF4CAF50),
                  textColor: Colors.white,
                  label: 'Đúng',
                ),
                _buildLegendItem(
                  color: Color(0xFFE53935),
                  textColor: Colors.white,
                  label: 'Sai',
                ),
              ],
              _buildLegendItem(
                color: Color(0xFFFF9800),
                textColor: Colors.white,
                label: 'Đánh dấu',
                hasFlag: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required Color textColor,
    required String label,
    bool hasFlag = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Stack(
            children: [
              Center(
                child: Text(
                  '1',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              if (hasFlag)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Color(0xFFFF9800),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 0.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

// Helper widget để tạo quick navigation
class QuickNavigationBar extends StatelessWidget {
  final int currentPart;
  final Function(int) onPartTap;
  final Map<int, int> partProgress; // part -> answered questions count

  const QuickNavigationBar({
    Key? key,
    required this.currentPart,
    required this.onPartTap,
    required this.partProgress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(7, (index) {
          final part = index + 1;
          final isCurrentPart = part == currentPart;
          final progress = partProgress[part] ?? 0;
          final totalQuestions = _getPartQuestionCount(part);
          
          return Expanded(
            child: GestureDetector(
              onTap: () => onPartTap(part),
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                decoration: BoxDecoration(
                  color: isCurrentPart 
                      ? _getPartColor(part) 
                      : _getPartColor(part).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: isCurrentPart 
                      ? Border.all(color: _getPartColor(part), width: 2)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'P$part',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isCurrentPart 
                            ? Colors.white 
                            : _getPartColor(part),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '$progress/$totalQuestions',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        color: isCurrentPart 
                            ? Colors.white70 
                            : _getPartColor(part).withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Color _getPartColor(int partNumber) {
    switch (partNumber) {
      case 1: return Color(0xFF4CAF50);
      case 2: return Color(0xFF2196F3);
      case 3: return Color(0xFFFF9800);
      case 4: return Color(0xFF9C27B0);
      case 5: return Color(0xFFE91E63);
      case 6: return Color(0xFF00BCD4);
      case 7: return Color(0xFF795548);
      default: return Color(0xFF607D8B);
    }
  }

  int _getPartQuestionCount(int part) {
    switch (part) {
      case 1: return 6;
      case 2: return 25;
      case 3: return 39;
      case 4: return 30;
      case 5: return 30;
      case 6: return 16;
      case 7: return 54;
      default: return 0;
    }
  }
}