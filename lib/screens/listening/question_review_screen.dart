import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import '../../config/colors.dart';
import '../../models/listening_passage.dart';

class QuestionReviewScreen extends StatefulWidget {
  final ListeningPassage passage;
  final Map<String, int> userAnswers;

  const QuestionReviewScreen({
    super.key,
    required this.passage,
    required this.userAnswers,
  });

  @override
  State<QuestionReviewScreen> createState() => _QuestionReviewScreenState();
}

class _QuestionReviewScreenState extends State<QuestionReviewScreen> {
  final _audioPlayer = AudioPlayer();
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _loadAudio();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadAudio() async {
    final audioUrl = widget.passage.audioUrl;
    if (audioUrl.isNotEmpty) {
      try {
        final source = audioUrl.startsWith('http')
            ? AudioSource.uri(Uri.parse(audioUrl))
            : AudioSource.asset(audioUrl);
        await _audioPlayer.setAudioSource(source);
      } catch (e) {
        print("Lỗi tải audio trong màn hình review: $e");
      }
    }
  }

  String _formatDuration(Duration d) {
    d ??= Duration.zero;
    return d.toString().split('.').first.padLeft(8, "0").substring(3);
  }

  @override
  Widget build(BuildContext context) {
    String title;
    if (widget.passage.part <= 2) {
      final questionNumber = widget.passage.questions.first.id.split('q').last;
      title = 'Xem lại Câu $questionNumber';
    } else {
      final firstQ = widget.passage.questions.first.id.split('q').last;
      final lastQ = widget.passage.questions.last.id.split('q').last;
      title = 'Xem lại các câu $firstQ - $lastQ';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.passage.imageUrl != null &&
                widget.passage.imageUrl!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: widget.passage.imageUrl!.startsWith('http')
                      ? Image.network(widget.passage.imageUrl!)
                      : Image.asset(widget.passage.imageUrl!),
                ),
              ),
            _buildAudioControls(),
            const SizedBox(height: 24),
            ...widget.passage.questions.map((question) {
              return _buildSingleQuestionReview(question);
            }).toList(),
            const SizedBox(height: 24),
            _buildTranscriptCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleQuestionReview(ListeningItem question) {
    final correctAnswerIndex = (question.correctAnswer.codeUnitAt(0)) - 65;
    final userAnswerIndex = widget.userAnswers[question.id];
    final questionNumberText = question.id.split('q').last;

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Câu $questionNumberText. ${question.questionText}',
              style:
                  GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            ...List.generate(question.options.length, (index) {
              return _buildAnswerOption(
                optionText: question.options[index],
                index: index,
                correctAnswerIndex: correctAnswerIndex,
                userAnswerIndex: userAnswerIndex,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioControls() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(width: 48),
                IconButton(
                  icon: StreamBuilder<PlayerState>(
                    stream: _audioPlayer.playerStateStream,
                    builder: (context, snapshot) {
                      final playerState = snapshot.data;
                      final playing = playerState?.playing;
                      if (playing != true) {
                        return const Icon(Icons.play_arrow_rounded);
                      } else {
                        return const Icon(Icons.pause_rounded);
                      }
                    },
                  ),
                  iconSize: 40,
                  color: AppColors.primary,
                  onPressed: () {
                    if (_audioPlayer.playing) {
                      _audioPlayer.pause();
                    } else if (_audioPlayer.processingState ==
                        ProcessingState.completed) {
                      _audioPlayer.seek(Duration.zero);
                      _audioPlayer.play();
                    } else {
                      _audioPlayer.play();
                    }
                  },
                ),
                PopupMenuButton<double>(
                  onSelected: (speed) {
                    setState(() => _playbackSpeed = speed);
                    _audioPlayer.setSpeed(speed);
                  },
                  itemBuilder: (context) => [0.5, 1.0, 1.25, 1.5]
                      .map((speed) =>
                          PopupMenuItem(value: speed, child: Text('${speed}x')))
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${_playbackSpeed}x',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            StreamBuilder<Duration?>(
              stream: _audioPlayer.positionStream,
              builder: (context, snapshot) {
                final position = snapshot.data ?? Duration.zero;
                final duration = _audioPlayer.duration ?? Duration.zero;
                return Row(
                  children: [
                    Text(_formatDuration(position)),
                    Expanded(
                      child: Slider(
                        value: position.inSeconds.toDouble(),
                        max: duration.inSeconds
                            .toDouble()
                            .clamp(0.0, double.infinity),
                        onChanged: (value) {
                          _audioPlayer.seek(Duration(seconds: value.round()));
                        },
                      ),
                    ),
                    Text(_formatDuration(duration)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerOption({
    required String optionText,
    required int index,
    required int correctAnswerIndex,
    int? userAnswerIndex,
  }) {
    Color textColor = AppColors.textPrimary;
    Widget? leadingIcon;

    if (index == correctAnswerIndex) {
      textColor = Colors.green.shade800;
      leadingIcon = Icon(Icons.check_circle_outline, color: Colors.green.shade800);
    } else if (index == userAnswerIndex) {
      textColor = Colors.red.shade800;
      leadingIcon = Icon(Icons.highlight_off, color: Colors.red.shade800);
    }

    return ListTile(
      dense: true,
      leading: leadingIcon,
      title: Text(optionText,
          style: TextStyle(
            color: textColor,
            fontWeight: index == correctAnswerIndex ? FontWeight.bold : FontWeight.normal,
          )),
    );
  }

  Widget _buildTranscriptCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Transcript:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(height: 24),
            Text(widget.passage.transcript ?? 'Không có transcript.'),
          ],
        ),
      ),
    );
  }
}