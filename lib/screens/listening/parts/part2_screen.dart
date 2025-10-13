import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

class Part2Screen extends StatefulWidget {
  final int timeLimit;

  const Part2Screen({
    Key? key,
    this.timeLimit = 0,
  }) : super(key: key);

  @override
  State<Part2Screen> createState() => _Part2ScreenState();
}

class _Part2ScreenState extends State<Part2Screen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  Timer? _countdownTimer;
  int _remainingSeconds = 0;
  
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _volume = 1.0;
  double _playbackSpeed = 1.0;
  bool _isMuted = false;
  double _volumeBeforeMute = 1.0;
  
  int _currentQuestionIndex = 0;
  Map<int, String> _userAnswers = {};
  Map<int, bool> _markedQuestions = {};
  
  // Part 2: 25 câu (từ câu 7-31)
  // Part 2: 25 câu (từ câu 7-31)
final List<Map<String, dynamic>> _questions = [
  {
    'id': 7,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q7.mp3',
    'correctAnswer': 'C', // <-- Thay đáp án đúng ở đây
  },
  {
    'id': 8,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q8.mp3',
    'correctAnswer': 'B', // <-- Thay đáp án đúng ở đây
  },
  {
    'id': 9,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q9.mp3',
    'correctAnswer': 'A', // <-- Thay đáp án đúng ở đây
  },
  {
    'id': 10,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q10.mp3',
    'correctAnswer': 'B',
  },
  {
    'id': 11,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q11.mp3',
    'correctAnswer': 'C',
  },
  {
    'id': 12,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q12.mp3',
    'correctAnswer': 'B',
  },
  {
    'id': 13,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q13.mp3',
    'correctAnswer': 'A',
  },
  {
    'id': 14,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q14.mp3',
    'correctAnswer': 'B',
  },
  {
    'id': 15,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q15.mp3',
    'correctAnswer': 'B',
  },
  {
    'id': 16,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q16.mp3',
    'correctAnswer': 'A',
  },
  {
    'id': 17,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q17.mp3',
    'correctAnswer': 'C',
  },
  {
    'id': 18,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q18.mp3',
    'correctAnswer': 'B',
  },
  {
    'id': 19,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q19.mp3',
    'correctAnswer': 'C',
  },
  {
    'id': 20,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q20.mp3',
    'correctAnswer': 'A',
  },
  {
    'id': 21,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q21.mp3',
    'correctAnswer': 'B',
  },
  {
    'id': 22,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q22.mp3',
    'correctAnswer': 'C',
  },
  {
    'id': 23,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q23.mp3',
    'correctAnswer': 'B',
  },
  {
    'id': 24,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q24.mp3',
    'correctAnswer': 'A',
  },
  {
    'id': 25,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q25.mp3',
    'correctAnswer': 'C',
  },
  {
    'id': 26,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q26.mp3',
    'correctAnswer': 'A',
  },
  {
    'id': 27,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q27.mp3',
    'correctAnswer': 'C',
  },
  {
    'id': 28,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q28.mp3',
    'correctAnswer': 'A',
  },
  {
    'id': 29,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q29.mp3',
    'correctAnswer': 'B',
  },
  {
    'id': 30,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q30.mp3',
    'correctAnswer': 'C',
  },
  {
    'id': 31,
    'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part2/part2_q31.mp3',
    'correctAnswer': 'A',
  },
];

  // Hàm lấy số câu hiển thị (7-31)
  int get _currentQuestionNumber => _currentQuestionIndex + 7;

  @override
  void initState() {
    super.initState();
    _setupAudioListeners();
    _initializeTimer();
    _initAudio();
  }

  void _setupAudioListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _isPlaying = state == PlayerState.playing);
    });
    _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) setState(() => _duration = duration);
    });
    _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) setState(() => _position = position);
    });
    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) setState(() {
        _position = _duration;
        _isPlaying = false;
      });
    });
  }

  void _initializeTimer() {
    if (widget.timeLimit > 0) {
      _remainingSeconds = widget.timeLimit * 60;
      _startCountdown();
    }
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            _countdownTimer?.cancel();
            _finishTest();
          }
        });
      }
    });
  }

  Future<void> _initAudio() async {
    await Future.delayed(const Duration(milliseconds: 300));
    await _playCurrentAudio();
  }

  Future<void> _playCurrentAudio() async {
    try {
      await _audioPlayer.stop();
      
      final question = _questions[_currentQuestionIndex];
      String audioPath = question['audioUrl'] as String;
      
      if (audioPath.startsWith('http://') || audioPath.startsWith('https://')) {
        await _audioPlayer.play(UrlSource(audioPath));
      } else {
        if (audioPath.startsWith('assets/')) {
          audioPath = audioPath.replaceFirst('assets/', '');
        }
        await _audioPlayer.play(AssetSource(audioPath));
      }
      
      await _audioPlayer.setVolume(_volume);
      await _audioPlayer.setPlaybackRate(_playbackSpeed);
      setState(() => _position = Duration.zero);
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.resume();
    }
  }

  Future<void> _seekTo(Duration position) async {
    await _audioPlayer.seek(position);
  }

  Future<void> _changeVolume(double value) async {
    setState(() {
      _volume = value;
      _isMuted = value == 0;
      if (value > 0) _volumeBeforeMute = value;
    });
    await _audioPlayer.setVolume(value);
  }

  Future<void> _toggleMute() async {
    await _changeVolume(_isMuted || _volume == 0 ? _volumeBeforeMute : 0);
  }

  Future<void> _changePlaybackSpeed(double speed) async {
    setState(() => _playbackSpeed = speed);
    await _audioPlayer.setPlaybackRate(speed);
  }

  void _showSpeedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tốc độ phát'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tốc độ:'),
                    Text('${_playbackSpeed.toStringAsFixed(2)}x',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                Slider(
                  value: _playbackSpeed,
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  onChanged: (value) => setDialogState(() => _changePlaybackSpeed(value)),
                ),
                Wrap(
                  spacing: 8,
                  children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
                    return ChoiceChip(
                      label: Text('${speed}x'),
                      selected: _playbackSpeed == speed,
                      onSelected: (selected) {
                        if (selected) setDialogState(() => _changePlaybackSpeed(speed));
                      },
                    );
                  }).toList(),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng')),
        ],
      ),
    );
  }

  void _toggleMarkQuestion() {
    setState(() {
      if (_markedQuestions[_currentQuestionIndex] == true) {
        _markedQuestions.remove(_currentQuestionIndex);
      } else {
        _markedQuestions[_currentQuestionIndex] = true;
      }
    });
  }

  void _showQuestionNavigator() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Danh sách câu hỏi', 
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), 
                  onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 8),
            Text('Part 2: Câu 7-31', 
              style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  childAspectRatio: 1,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  final isAnswered = _userAnswers.containsKey(index);
                  final isMarked = _markedQuestions[index] == true;
                  final isCurrent = index == _currentQuestionIndex;
                  final questionNumber = index + 7; // Hiển thị 7-31
                  
                  Color bgColor = isAnswered ? Colors.green 
                    : isMarked ? Colors.orange : Colors.grey[300]!;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() => _currentQuestionIndex = index);
                      _playCurrentAudio();
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(8),
                        border: isCurrent ? Border.all(color: Colors.blue, width: 3) : null,
                      ),
                      child: Center(
                        child: Text('$questionNumber',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isAnswered || isMarked ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showSubmitConfirmation();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9800),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Nộp bài', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSubmitConfirmation() {
    final unansweredCount = _questions.length - _userAnswers.length;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận nộp bài'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bạn đã làm: ${_userAnswers.length}/${_questions.length} câu'),
            if (unansweredCount > 0) ...[
              const SizedBox(height: 8),
              Text('Còn $unansweredCount câu chưa làm',
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
            ],
            const SizedBox(height: 16),
            const Text('Bạn có chắc muốn nộp bài không?'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), 
            child: const Text('Tiếp tục làm')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _finishTest();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF9800),
              foregroundColor: Colors.white,
            ),
            child: const Text('Nộp bài'),
          ),
        ],
      ),
    );
  }

  void _selectAnswer(String answer) {
    setState(() => _userAnswers[_currentQuestionIndex] = answer);
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() => _currentQuestionIndex++);
      _playCurrentAudio();
    } else {
      _finishTest();
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() => _currentQuestionIndex--);
      _playCurrentAudio();
    }
  }

  void _finishTest() {
    _countdownTimer?.cancel();
    
    int correctCount = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_userAnswers[i] == _questions[i]['correctAnswer']) {
        correctCount++;
      }
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Hoàn thành!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Bạn đã hoàn thành Part 2'),
            const SizedBox(height: 16),
            Text('Điểm: $correctCount/${_questions.length}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, 
                color: Color(0xFFFF9800))),
            const SizedBox(height: 8),
            Text('Số câu làm: ${_userAnswers.length}/${_questions.length}',
              style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Về trang chủ'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}';
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedAnswer = _userAnswers[_currentQuestionIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Part 2: Question-Response'),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_markedQuestions[_currentQuestionIndex] == true 
              ? Icons.flag : Icons.flag_outlined),
            onPressed: _toggleMarkQuestion,
          ),
          IconButton(
            icon: const Icon(Icons.grid_view),
            onPressed: _showQuestionNavigator,
          ),
          IconButton(
            icon: const Icon(Icons.check_circle_outline),
            onPressed: _showSubmitConfirmation,
          ),
          if (widget.timeLimit > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: (_remainingSeconds < 60 ? Colors.red : Colors.white)
                      .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.timer, size: 18, 
                        color: _remainingSeconds < 60 ? Colors.red : Colors.white),
                      const SizedBox(width: 4),
                      Text(_formatTime(_remainingSeconds),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                          color: _remainingSeconds < 60 ? Colors.red : Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / _questions.length,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF9800)),
            minHeight: 8,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Câu $_currentQuestionNumber/31',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                          color: Color(0xFFFF9800))),
                      if (_markedQuestions[_currentQuestionIndex] == true)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.flag, size: 14, color: Colors.white),
                              SizedBox(width: 4),
                              Text('Đã đánh dấu',
                                style: TextStyle(color: Colors.white, fontSize: 12,
                                  fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    color: const Color(0xFFFF9800).withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Icon(Icons.headphones, size: 64, color: Color(0xFFFF9800)),
                          const SizedBox(height: 16),
                          const Text('Part 2: Question-Response',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center),
                          const SizedBox(height: 8),
                          Text('Nghe câu hỏi và chọn câu trả lời phù hợp nhất',
                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                            textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Slider(
                            value: _position.inSeconds.toDouble(),
                            max: _duration.inSeconds.toDouble() > 0 
                              ? _duration.inSeconds.toDouble() : 1.0,
                            onChanged: (value) => _seekTo(Duration(seconds: value.toInt())),
                            activeColor: const Color(0xFFFF9800),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_formatDuration(_position),
                                  style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                Text(_formatDuration(_duration),
                                  style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(_isMuted || _volume == 0 ? Icons.volume_off 
                                  : _volume > 0.5 ? Icons.volume_up : Icons.volume_down, size: 20),
                                onPressed: _toggleMute,
                                padding: EdgeInsets.zero,
                              ),
                              Expanded(
                                child: Slider(
                                  value: _volume,
                                  min: 0.0,
                                  max: 1.0,
                                  activeColor: const Color(0xFFFF9800),
                                  onChanged: (value) => _changeVolume(value),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFF9800),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow,
                                    color: Colors.white, size: 28),
                                  onPressed: _togglePlayPause,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.speed, size: 20),
                                onPressed: _showSpeedDialog,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Chọn đáp án:', 
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  ...['A', 'B', 'C'].map((option) {
                    final isSelected = selectedAnswer == option;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => _selectAnswer(option),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFFF9800).withOpacity(0.1) 
                              : Colors.white,
                            border: Border.all(
                              color: isSelected ? const Color(0xFFFF9800) : Colors.grey[300]!,
                              width: isSelected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFFFF9800) : Colors.grey[200],
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(option,
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white : Colors.black87)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text('Chọn đáp án $option'),
                              const Spacer(),
                              if (isSelected) 
                                const Icon(Icons.check_circle, color: Color(0xFFFF9800)),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1),
                blurRadius: 4, offset: const Offset(0, -2))],
            ),
            child: Row(
              children: [
                if (_currentQuestionIndex > 0)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _previousQuestion,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Câu trước'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Color(0xFFFF9800)),
                        foregroundColor: const Color(0xFFFF9800),
                      ),
                    ),
                  ),
                if (_currentQuestionIndex > 0) const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: selectedAnswer != null ? _nextQuestion : null,
                    icon: Icon(_currentQuestionIndex < _questions.length - 1
                      ? Icons.arrow_forward : Icons.check),
                    label: Text(_currentQuestionIndex < _questions.length - 1
                      ? 'Câu tiếp' : 'Hoàn thành'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: const Color(0xFFFF9800),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}