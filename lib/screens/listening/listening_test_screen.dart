import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import '../../config/colors.dart';
import '../../models/listening_passage.dart';
import '../../services/listening_repo.dart';
import 'test_result_screen.dart';

class ListeningTestScreen extends StatefulWidget {
  final int partNumber;
  final String testId;
  final int timeLimit;

  const ListeningTestScreen({
    super.key,
    required this.partNumber,
    required this.testId,
    required this.timeLimit,
  });

  @override
  State<ListeningTestScreen> createState() => _ListeningTestScreenState();
}

class _ListeningTestScreenState extends State<ListeningTestScreen> {
  late Future<List<ListeningPassage>> _futurePassages;

  @override
  void initState() {
    super.initState();
    _futurePassages =
        ListeningRepo.loadTestPassages(widget.partNumber, widget.testId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<ListeningPassage>>(
        future: _futurePassages,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
                appBar: AppBar(title: const Text('Đang tải đề...')),
                body: const Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return Scaffold(
                appBar: AppBar(title: const Text('Lỗi')),
                body: const Center(
                    child: Text(
                        'Không thể tải đề thi. Vui lòng kiểm tra lại file JSON.')));
          }

          return TestInterface(
            passages: snapshot.data!,
            partNumber: widget.partNumber,
            timeLimitInMinutes: widget.timeLimit,
          );
        },
      ),
    );
  }
}

class TestInterface extends StatefulWidget {
  final List<ListeningPassage> passages;
  final int partNumber;
  final int timeLimitInMinutes;

  const TestInterface({
    super.key,
    required this.passages,
    required this.partNumber,
    required this.timeLimitInMinutes,
  });

  @override
  State<TestInterface> createState() => _TestInterfaceState();
}

class _TestInterfaceState extends State<TestInterface> {
  int _currentPassageIndex = 0;
  late final AudioPlayer _audioPlayer;
  late final Map<String, int> _userAnswers;
  late final List<bool> _flags;
  Timer? _timer;
  late int _remainingSeconds;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _userAnswers = {};
    _flags = List<bool>.filled(widget.passages.length, false);
    _audioPlayer = AudioPlayer();
    _loadAudioForCurrentPassage();
    if (widget.timeLimitInMinutes > 0) {
      _remainingSeconds = widget.timeLimitInMinutes * 60;
      startTimer();
    }
  }
  
  void startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        if (mounted) setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        _submitTest();
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadAudioForCurrentPassage() async {
    final audioUrl = widget.passages[_currentPassageIndex].audioUrl;
    try {
      await _audioPlayer.stop();
      if (audioUrl.isNotEmpty) {
        AudioSource source;
        if (audioUrl.startsWith('http')) {
          source = LockCachingAudioSource(
            Uri.parse(audioUrl),
            tag: MediaItem(
              id: widget.passages[_currentPassageIndex].id,
              title:
                  'Part ${widget.partNumber} - Passage ${_currentPassageIndex + 1}',
            ),
          );
        } else {
          source = AudioSource.asset(
            audioUrl,
            tag: MediaItem(
              id: widget.passages[_currentPassageIndex].id,
              title:
                  'Part ${widget.partNumber} - Passage ${_currentPassageIndex + 1}',
            ),
          );
        }
        await _audioPlayer.setAudioSource(source,
            preload: true, initialPosition: Duration.zero);
        await _audioPlayer.setSpeed(_playbackSpeed);
      }
    } catch (e) {
      print("Lỗi tải audio: $e");
    }
  }

  void _selectAnswer(String questionId, int answerIndex) {
    setState(() {
      _userAnswers[questionId] = answerIndex;
    });
  }

  void _goToPassage(int index) {
    if (index >= 0 && index < widget.passages.length) {
      setState(() {
        _currentPassageIndex = index;
        _loadAudioForCurrentPassage();
      });
    }
  }

  void _toggleFlag() {
    setState(() {
      _flags[_currentPassageIndex] = !_flags[_currentPassageIndex];
    });
  }

  void _submitTest() {
    _timer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => TestResultScreen(
          passages: widget.passages,
          userAnswers: _userAnswers,
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    d ??= Duration.zero;
    return d.toString().split('.').first.padLeft(8, "0").substring(3);
  }

  @override
  Widget build(BuildContext context) {
    bool isSingleQuestionPart = widget.partNumber == 1 || widget.partNumber == 2;

    return Scaffold(
      appBar: AppBar(
        title: Text('Làm bài thi Part ${widget.partNumber}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_circle_outline),
            onPressed: _showSubmitDialog,
            tooltip: 'Nộp bài',
          ),
        ],
      ),
      body: Column(
        children: [
          if (isSingleQuestionPart) _buildQuestionNavigator(),
          if (widget.timeLimitInMinutes > 0 && !isSingleQuestionPart)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _formatDuration(Duration(seconds: _remainingSeconds)),
                      style: GoogleFonts.inter(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: isSingleQuestionPart
                ? _buildPart1And2UI()
                : _buildPart3And4UI(),
          ),
          _buildBottomNavigation(),
        ],
      ),
    );
  }

  void _showSubmitDialog() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text('Nộp bài'),
              content: const Text('Bạn có chắc chắn muốn nộp bài không?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Hủy'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _submitTest();
                  },
                  child: const Text('Nộp bài'),
                ),
              ],
            ));
  }

  Widget _buildPart1And2UI() {
    final currentPassage = widget.passages[_currentPassageIndex];
    if (currentPassage.questions.isEmpty) return const Center(child: Text("Lỗi: Không có câu hỏi cho đoạn này."));
    final currentQuestion = currentPassage.questions.first;
    final selectedAnswerIndex = _userAnswers[currentQuestion.id];
    final answerChoiceCount = (widget.partNumber == 2) ? 3 : 4;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          if (widget.timeLimitInMinutes > 0)
          Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 0, vertical: 8.0),
              child: Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _formatDuration(Duration(seconds: _remainingSeconds)),
                      style: GoogleFonts.inter(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          if (currentPassage.imageUrl != null &&
              currentPassage.imageUrl!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: currentPassage.imageUrl!.startsWith('http')
                    ? Image.network(currentPassage.imageUrl!, fit: BoxFit.cover)
                    : Image.asset(currentPassage.imageUrl!, fit: BoxFit.cover),
              ),
            ),
          _buildAudioControls(),
          const SizedBox(height: 24),
          ...List.generate(answerChoiceCount, (index) {
            return _buildAnswerOption(
              questionId: currentQuestion.id,
              text: String.fromCharCode(65 + index),
              index: index,
              isSelected: selectedAnswerIndex == index,
              onTap: () => _selectAnswer(currentQuestion.id, index),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPart3And4UI() {
    final currentPassage = widget.passages[_currentPassageIndex];
    if (currentPassage.questions.isEmpty) return const Center(child: Text("Lỗi: Không có câu hỏi cho đoạn này."));
    final firstQ = currentPassage.questions.first.id.split('q').last;
    final lastQ = currentPassage.questions.last.id.split('q').last;

    return Column(
      children: [
        _buildAudioControls(),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Questions $firstQ - $lastQ',
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: currentPassage.questions.length,
            itemBuilder: (context, index) {
              final question = currentPassage.questions[index];
              return _buildQuestionCard(question);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionNavigator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      color: Colors.grey.shade100,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(widget.passages.length, (index) {
            Color color = Colors.white;
            Color textColor = Colors.black87;
            
            final passage = widget.passages[index];
            if (passage.questions.isEmpty) return const SizedBox.shrink();

            if (_flags[index]) {
              color = Colors.amber.shade600;
              textColor = Colors.white;
            } else if (_userAnswers[passage.questions.first.id] != null) {
              color = Colors.green.shade600;
              textColor = Colors.white;
            }

            return GestureDetector(
              onTap: () => _goToPassage(index),
              child: Container(
                margin: EdgeInsets.only(
                    left: index == 0 ? 16 : 8,
                    right: index == widget.passages.length - 1 ? 16 : 0),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _currentPassageIndex == index
                        ? AppColors.primary
                        : Colors.grey.shade300,
                    width: _currentPassageIndex == index ? 3 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, color: textColor),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildAudioControls() {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
                IconButton(
                  icon: Icon(
                      _flags[_currentPassageIndex] ? Icons.flag : Icons.flag_outlined),
                  color: _flags[_currentPassageIndex]
                      ? Colors.amber.shade700
                      : Colors.grey,
                  onPressed: _toggleFlag,
                  tooltip: 'Đánh dấu',
                ),
                StreamBuilder<PlayerState>(
                  stream: _audioPlayer.playerStateStream,
                  builder: (context, snapshot) {
                    final playerState = snapshot.data;
                    final processingState = playerState?.processingState;
                    final playing = playerState?.playing;
                    if (processingState == ProcessingState.loading ||
                        processingState == ProcessingState.buffering) {
                      return Container(
                        margin: const EdgeInsets.all(8.0),
                        width: 24.0,
                        height: 24.0,
                        child: const CircularProgressIndicator(),
                      );
                    } else if (playing != true) {
                      return IconButton(
                        icon: const Icon(Icons.play_arrow_rounded),
                        iconSize: 40,
                        color: AppColors.primary,
                        onPressed: _audioPlayer.play,
                      );
                    } else if (processingState != ProcessingState.completed) {
                      return IconButton(
                        icon: const Icon(Icons.pause_rounded),
                        iconSize: 40,
                        color: AppColors.primary,
                        onPressed: _audioPlayer.pause,
                      );
                    } else {
                      return IconButton(
                        icon: const Icon(Icons.replay_rounded),
                        iconSize: 40,
                        color: AppColors.primary,
                        onPressed: () => _audioPlayer.seek(Duration.zero),
                      );
                    }
                  },
                ),
                PopupMenuButton<double>(
                  onSelected: (speed) {
                    setState(() => _playbackSpeed = speed);
                    _audioPlayer.setSpeed(speed);
                  },
                  itemBuilder: (context) => [0.5, 1.0, 1.25, 1.5]
                      .map((speed) => PopupMenuItem(
                          value: speed, child: Text('${speed}x')))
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

  Widget _buildQuestionCard(ListeningItem question) {
    final questionNumberText = question.id.split('q').last;
    final selectedAnswer = _userAnswers[question.id];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Câu $questionNumberText. ${question.questionText}',
              style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            ...List.generate(question.options.length, (index) {
              return RadioListTile<int>(
                contentPadding: EdgeInsets.zero,
                title: Text(question.options[index]),
                value: index,
                groupValue: selectedAnswer,
                onChanged: (value) {
                  if (value != null) {
                    _selectAnswer(question.id, value);
                  }
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerOption(
      {required String questionId,
      required String text,
      required int index,
      required bool isSelected,
      required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                isSelected ? AppColors.primary.withOpacity(0.1) : Colors.white,
            border: Border.all(
                color: isSelected ? AppColors.primary : Colors.grey.shade300,
                width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            CircleAvatar(
              backgroundColor:
                  isSelected ? AppColors.primary : Colors.grey.shade200,
              child: Text(text,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color:
                          isSelected ? Colors.white : AppColors.textPrimary)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    bool isSingleQuestionPart = widget.partNumber == 1 || widget.partNumber == 2;
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.arrow_back),
            label: Text(isSingleQuestionPart ? 'Câu trước' : 'Đoạn trước'),
            onPressed: _currentPassageIndex > 0
                ? () => _goToPassage(_currentPassageIndex - 1)
                : null,
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.arrow_forward),
            label: Text(isSingleQuestionPart ? 'Câu tiếp' : 'Đoạn tiếp'),
            onPressed: _currentPassageIndex < widget.passages.length - 1
                ? () => _goToPassage(_currentPassageIndex + 1)
                : null,
          ),
        ],
      ),
    );
  }
}