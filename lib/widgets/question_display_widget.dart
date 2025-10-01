import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:convert';
import 'dart:io';

class QuestionDisplayWidget extends StatefulWidget {
  final Map<String, dynamic> questionData;
  final int? selectedAnswer;
  final Function(int) onAnswerSelected;
  final bool showExplanation;

  const QuestionDisplayWidget({
    super.key,
    required this.questionData,
    this.selectedAnswer,
    required this.onAnswerSelected,
    this.showExplanation = false,
  });

  @override
  State<QuestionDisplayWidget> createState() => _QuestionDisplayWidgetState();
}

class _QuestionDisplayWidgetState extends State<QuestionDisplayWidget> {
  late AudioPlayer _audioPlayer;
  bool isPlaying = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _setupAudioPlayer();
  }

  void _setupAudioPlayer() {
    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state.playing;
          isLoading = state.processingState == ProcessingState.loading;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAudio() async {
    try {
      final audioPath = widget.questionData['audio_path'] as String?;
      if (audioPath != null && audioPath.isNotEmpty) {
        await _audioPlayer.setAsset(audioPath);
        await _audioPlayer.play();
      }
    } catch (e) {
      print('Error playing audio: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể phát âm thanh: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
  }

  @override
  Widget build(BuildContext context) {
    final part = widget.questionData['part'] as int;
    final questionNumber = widget.questionData['question_number'] as int;
    final choices = json.decode(widget.questionData['choices'] as String) as List<dynamic>;
    final correctAnswerIndex = widget.questionData['correct_answer_index'] as int;

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(part, questionNumber),
            const SizedBox(height: 16),

            // Image (for Part 1)
            if (part == 1) _buildImageDisplay(),

            // Audio controls (for listening parts)
            if (part <= 4) _buildAudioControls(),

            // Question text
            _buildQuestionText(),

            // Passage (for Part 6, 7)
            if (widget.questionData['passage_text'] != null)
              _buildPassageText(),

            const SizedBox(height: 16),

            // Choices
            _buildChoices(choices, correctAnswerIndex),

            // Explanation (if showing results)
            if (widget.showExplanation) _buildExplanation(),

            // Transcript (for listening questions)
            if (widget.showExplanation && part <= 4) _buildTranscript(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int part, int questionNumber) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: part <= 4 ? Colors.blue : Colors.orange,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Part $part',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Question $questionNumber',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const Spacer(),
        if (widget.questionData['difficulty'] != null)
          _buildDifficultyIndicator(),
      ],
    );
  }

  Widget _buildDifficultyIndicator() {
    final difficulty = widget.questionData['difficulty'] as int;
    Color color;
    String text;
    
    switch (difficulty) {
      case 1:
        color = Colors.green;
        text = 'Easy';
        break;
      case 2:
        color = Colors.orange;
        text = 'Medium';
        break;
      case 3:
        color = Colors.red;
        text = 'Hard';
        break;
      default:
        color = Colors.grey;
        text = 'Unknown';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildImageDisplay() {
    final imagePath = widget.questionData['image_path'] as String?;
    if (imagePath == null || imagePath.isEmpty) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Hình ảnh không có sẵn',
              style: GoogleFonts.inter(color: Colors.grey[500]),
            ),
            Text(
              imagePath ?? 'No path',
              style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          imagePath,
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.broken_image, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text(
                    'Không thể tải hình ảnh',
                    style: GoogleFonts.inter(color: Colors.grey[500]),
                  ),
                  Text(
                    imagePath ?? 'No path',
                    style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[400]),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAudioControls() {
    final audioPath = widget.questionData['audio_path'] as String?;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.headphones, color: Colors.blue[600]),
          const SizedBox(width: 12),
          Text(
            'Audio Question',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              color: Colors.blue[700],
            ),
          ),
          const Spacer(),
          if (audioPath != null && audioPath.isNotEmpty)
            Row(
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    onPressed: isPlaying ? _stopAudio : _playAudio,
                    icon: Icon(
                      isPlaying ? Icons.stop : Icons.play_arrow,
                      color: Colors.blue[600],
                    ),
                    tooltip: isPlaying ? 'Stop' : 'Play',
                  ),
              ],
            )
          else
            Text(
              'Audio không có sẵn',
              style: GoogleFonts.inter(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuestionText() {
    final questionText = widget.questionData['question_text'] as String?;
    if (questionText == null || questionText.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Text(
        questionText,
        style: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.grey[800],
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildPassageText() {
    final passageText = widget.questionData['passage_text'] as String?;
    if (passageText == null || passageText.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Text(
        passageText.replaceAll('\\n', '\n'),
        style: GoogleFonts.inter(
          fontSize: 14,
          color: Colors.grey[700],
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildChoices(List<dynamic> choices, int correctAnswerIndex) {
    return Column(
      children: choices.asMap().entries.map((entry) {
        final index = entry.key;
        final choice = entry.value.toString();
        final isSelected = widget.selectedAnswer == index;
        final isCorrect = index == correctAnswerIndex;
        
        Color? backgroundColor;
        Color? textColor;
        Color? borderColor;

        if (widget.showExplanation) {
          if (isCorrect) {
            backgroundColor = Colors.green[50];
            borderColor = Colors.green;
            textColor = Colors.green[700];
          } else if (isSelected && !isCorrect) {
            backgroundColor = Colors.red[50];
            borderColor = Colors.red;
            textColor = Colors.red[700];
          }
        } else if (isSelected) {
          backgroundColor = Colors.blue[50];
          borderColor = Colors.blue;
          textColor = Colors.blue[700];
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: widget.showExplanation ? null : () => widget.onAnswerSelected(index),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: borderColor ?? Colors.grey[300]!,
                  width: borderColor != null ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected || (widget.showExplanation && isCorrect)
                          ? (textColor ?? Colors.blue)
                          : Colors.transparent,
                      border: Border.all(
                        color: textColor ?? Colors.grey[400]!,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        String.fromCharCode(65 + index), // A, B, C, D
                        style: GoogleFonts.inter(
                          color: isSelected || (widget.showExplanation && isCorrect)
                              ? Colors.white
                              : (textColor ?? Colors.grey[600]),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      choice,
                      style: GoogleFonts.inter(
                        color: textColor ?? Colors.grey[800],
                        fontSize: 14,
                        fontWeight: isSelected || (widget.showExplanation && isCorrect)
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (widget.showExplanation && isCorrect)
                    Icon(Icons.check_circle, color: Colors.green),
                  if (widget.showExplanation && isSelected && !isCorrect)
                    Icon(Icons.cancel, color: Colors.red),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildExplanation() {
    final explanation = widget.questionData['explanation'] as String?;
    if (explanation == null || explanation.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: Colors.green[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'Giải thích',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            explanation,
            style: GoogleFonts.inter(
              color: Colors.green[700],
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranscript() {
    final transcript = widget.questionData['transcript'] as String?;
    if (transcript == null || transcript.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.transcribe, color: Colors.blue[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'Transcript',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            transcript,
            style: GoogleFonts.inter(
              color: Colors.blue[700],
              fontSize: 14,
              height: 1.5,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
} 