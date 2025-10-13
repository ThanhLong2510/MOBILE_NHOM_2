import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import '../../../services/data_service.dart';
import '../../../services/firebase_service.dart';
class Part1Screen extends StatefulWidget {
  final int timeLimit;
  final List<Map<String, dynamic>>? questions; // ← Có thể null nếu dùng hard-code

  const Part1Screen({
    Key? key,
    this.timeLimit = 0,
    this.questions, // ← Optional
  }) : super(key: key);

  @override
  State<Part1Screen> createState() => _Part1ScreenState();
}

class _Part1ScreenState extends State<Part1Screen> {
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
  
  // ✅ DÙNG questions từ widget hoặc fallback hard-code
  late final List<Map<String, dynamic>> _questions;

  @override
  void initState() {
    super.initState();
    
    // ✅ INIT QUESTIONS
    _questions = widget.questions ?? [
      {
        'id': 1,
        'imageUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q1.png',
        'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q1.mp3',
        'correctAnswer': 'B',
      },
      {
        'id': 2,
        'imageUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q2.png',
        'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q2.mp3',
        'correctAnswer': 'C',
      },
      {
        'id': 3,
        'imageUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q3.png',
        'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q3.mp3',
        'correctAnswer': 'A',
      },
      {
        'id': 4,
        'imageUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q4.png',
        'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q4.mp3',
        'correctAnswer': 'D',
      },
      {
        'id': 5,
        'imageUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q5.png',
        'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q5.mp3',
        'correctAnswer': 'B',
      },
      {
        'id': 6,
        'imageUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q6.png',
        'audioUrl': 'https://haihihihihu.github.io/toeic-audio/audio/part1/part1_q6.mp3',
        'correctAnswer': 'C',
      },
    ];
    
    _setupAudioListeners();
    _initializeTimer();
    _initAudio();
  }

  void _setupAudioListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });

    _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) {
        setState(() {
          _duration = duration;
        });
      }
    });

    _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() {
          _position = position;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _position = _duration;
          _isPlaying = false;
        });
      }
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
      
      setState(() {
        _position = Duration.zero;
      });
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
    if (!_isPlaying && _position == _duration) {
      await _audioPlayer.pause();
    }
  }

  Future<void> _changeVolume(double value) async {
    setState(() {
      _volume = value;
      _isMuted = value == 0;
      if (value > 0) {
        _volumeBeforeMute = value;
      }
    });
    await _audioPlayer.setVolume(value);
  }

  Future<void> _toggleMute() async {
    if (_isMuted || _volume == 0) {
      await _changeVolume(_volumeBeforeMute);
    } else {
      await _changeVolume(0);
    }
  }

  Future<void> _changePlaybackSpeed(double speed) async {
    setState(() {
      _playbackSpeed = speed;
    });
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
                    Text(
                      '${_playbackSpeed.toStringAsFixed(2)}x',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _playbackSpeed,
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  label: '${_playbackSpeed.toStringAsFixed(2)}x',
                  onChanged: (value) {
                    setDialogState(() {
                      _changePlaybackSpeed(value);
                    });
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
                    return ChoiceChip(
                      label: Text('${speed}x'),
                      selected: _playbackSpeed == speed,
                      onSelected: (selected) {
                        if (selected) {
                          setDialogState(() {
                            _changePlaybackSpeed(speed);
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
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
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.7,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Danh sách câu hỏi',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _buildLegend(Colors.green, 'Đã trả lời', _userAnswers.length),
                    _buildLegend(Colors.orange, 'Đánh dấu', _markedQuestions.length),
                    _buildLegend(Colors.grey[300]!, 'Chưa trả lời', 
                      _questions.length - _userAnswers.length),
                  ],
                ),
                
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                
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
                      
                      Color bgColor;
                      if (isAnswered) {
                        bgColor = Colors.green;
                      } else if (isMarked) {
                        bgColor = Colors.orange;
                      } else {
                        bgColor = Colors.grey[300]!;
                      }
                      
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _currentQuestionIndex = index;
                          });
                          _playCurrentAudio();
                          Navigator.pop(context);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: isCurrent
                                ? Border.all(color: Colors.blue, width: 3)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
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
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Nộp bài',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLegend(Color color, String label, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$label ($count)',
          style: const TextStyle(fontSize: 12),
        ),
      ],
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
              Text(
                'Còn $unansweredCount câu chưa làm',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text('Bạn có chắc muốn nộp bài không?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tiếp tục làm'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _finishTest();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
            ),
            child: const Text('Nộp bài'),
          ),
        ],
      ),
    );
  }

  void _selectAnswer(String answer) {
    setState(() {
      _userAnswers[_currentQuestionIndex] = answer;
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
      _playCurrentAudio();
    } else {
      _finishTest();
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
      _playCurrentAudio();
    }
  }

  // ✅ UPDATED: Save to Firebase + Update Streak
  Future<void> _finishTest() async {
    _countdownTimer?.cancel();
    
    // Calculate score
    int correctCount = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_userAnswers[i] == _questions[i]['correctAnswer']) {
        correctCount++;
      }
    }
    
    // ✅ SAVE TO FIREBASE + SQFLITE
    try {
      if (FirebaseService.isLoggedIn) {
        await DataService.saveTestResult(
          part: 'part1',
          testId: 1, // TODO: Get from test config
          score: correctCount,
          total: _questions.length,
        );

        await DataService.updateStreak();
        
        print('✅ Result saved to Firebase & SQLite');
      } else {
        print('⚠️ Not logged in - result not saved');
      }
    } catch (e) {
      print('❌ Error saving result: $e');
      // Still show result even if save fails
    }
    
    // Show result dialog
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Hoàn thành!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Bạn đã hoàn thành Part 1'),
            const SizedBox(height: 16),
            Text(
              'Điểm: $correctCount/${_questions.length}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4CAF50),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Số câu làm: ${_userAnswers.length}/${_questions.length}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            if (FirebaseService.isLoggedIn) ...[
              const SizedBox(height: 12),
              const Text(
                '✅ Kết quả đã được lưu',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green,
                ),
              ),
            ],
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
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentQuestionIndex];
    final selectedAnswer = _userAnswers[_currentQuestionIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Part 1: Photographs'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              _markedQuestions[_currentQuestionIndex] == true 
                  ? Icons.flag 
                  : Icons.flag_outlined,
            ),
            onPressed: _toggleMarkQuestion,
            tooltip: 'Đánh dấu',
          ),
          IconButton(
            icon: const Icon(Icons.grid_view),
            onPressed: _showQuestionNavigator,
            tooltip: 'Danh sách câu hỏi',
          ),
          IconButton(
            icon: const Icon(Icons.check_circle_outline),
            onPressed: _showSubmitConfirmation,
            tooltip: 'Nộp bài',
          ),
          if (widget.timeLimit > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _remainingSeconds < 60 
                        ? Colors.red.withOpacity(0.2)
                        : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.timer,
                        size: 18,
                        color: _remainingSeconds < 60 ? Colors.red : Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTime(_remainingSeconds),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _remainingSeconds < 60 ? Colors.red : Colors.white,
                        ),
                      ),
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
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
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
                      Text(
                        'Câu ${_currentQuestionIndex + 1}/${_questions.length}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4CAF50),
                        ),
                      ),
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
                              Text(
                                'Đã đánh dấu',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  Card(
                    elevation: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: question['imageUrl'].toString().startsWith('http')
                            ? Image.network(
                                question['imageUrl'],
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) {
                                  return Container(
                                    color: Colors.grey[200],
                                    child: const Center(
                                      child: Icon(Icons.broken_image, size: 64, color: Colors.grey),
                                    ),
                                  );
                                },
                              )
                            : Image.asset(
                                question['imageUrl'],
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) {
                                  return Container(
                                    color: Colors.grey[200],
                                    child: const Center(
                                      child: Icon(Icons.broken_image, size: 64, color: Colors.grey),
                                    ),
                                  );
                                },
                              ),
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
                                ? _duration.inSeconds.toDouble() 
                                : 1.0,
                            onChanged: (value) {
                              _seekTo(Duration(seconds: value.toInt()));
                            },
                            activeColor: const Color(0xFF4CAF50),
                          ),
                          
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(_position),
                                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                ),
                                Text(
                                  _formatDuration(_duration),
                                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  _isMuted || _volume == 0 
                                      ? Icons.volume_off 
                                      : _volume > 0.5 
                                          ? Icons.volume_up 
                                          : Icons.volume_down,
                                  size: 20,
                                ),
                                onPressed: _toggleMute,
                                padding: EdgeInsets.zero,
                              ),
                              Expanded(
                                child: Slider(
                                  value: _volume,
                                  min: 0.0,
                                  max: 1.0,
                                  activeColor: const Color(0xFF4CAF50),
                                  onChanged: (value) {
                                    _changeVolume(value);
                                  },
                                ),
                              ),
                              
                              const SizedBox(width: 8),
                              
                              Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xFF4CAF50),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    _isPlaying ? Icons.pause : Icons.play_arrow,
                                    color: Colors.white,
                                    size: 28,
                                  ),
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
                  const Text('Chọn đáp án:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  
                  ...['A', 'B', 'C', 'D'].map((option) {
                    final isSelected = selectedAnswer == option;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => _selectAnswer(option),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.white,
                            border: Border.all(
                              color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[300]!,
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
                                  color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[200],
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    option,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text('Chọn đáp án $option'),
                              const Spacer(),
                              if (isSelected) const Icon(Icons.check_circle, color: Color(0xFF4CAF50)),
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
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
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
                        side: const BorderSide(color: Color(0xFF4CAF50)),
                        foregroundColor: const Color(0xFF4CAF50),
                      ),
                    ),
                  ),
                if (_currentQuestionIndex > 0) const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: selectedAnswer != null ? _nextQuestion : null,
                    icon: Icon(_currentQuestionIndex < _questions.length - 1
                        ? Icons.arrow_forward
                        : Icons.check),
                    label: Text(_currentQuestionIndex < _questions.length - 1
                        ? 'Câu tiếp'
                        : 'Hoàn thành'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: const Color(0xFF4CAF50),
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