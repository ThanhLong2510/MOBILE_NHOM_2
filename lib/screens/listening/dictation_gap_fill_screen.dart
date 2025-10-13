import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../models/listening_item.dart';

class DictationGapFillScreen extends StatefulWidget {
  final List<ListeningItem> items;
  const DictationGapFillScreen({super.key, required this.items});

  @override
  State<DictationGapFillScreen> createState() => _DictationGapFillScreenState();
}

class _DictationGapFillScreenState extends State<DictationGapFillScreen> {
  final _player = AudioPlayer();
  final List<TextEditingController> _controllers = [];
  final List<FocusNode> _focusNodes = [];

  int _index = 0;
  bool _loading = true;
  String? _error;
  bool _showAnswer = false;

  Duration _duration = Duration.zero;
  double _speed = 1.0;
  int _loadToken = 0;

  List<String> _gaps = [];
  List<String> _textParts = [];

  @override
  void initState() {
    super.initState();

    _player.onDurationChanged.listen((d) {
      if (mounted) {
        setState(() => _duration = d);
      }
    });

    _player.setReleaseMode(ReleaseMode.stop);
    _loadCurrent();
  }

  @override
  void dispose() {
    _player.stop();
    _player.release();
    _player.dispose();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCurrent() async {
    final myToken = ++_loadToken;
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
      _showAnswer = false;
    });

    try {
      final item = widget.items[_index];
      
      // Parse gaps và text
      _gaps = item.getGaps();
      _textParts = _parseTextParts(item.transcript);

      // Clear old controllers
      for (var c in _controllers) {
        c.dispose();
      }
      for (var f in _focusNodes) {
        f.dispose();
      }
      _controllers.clear();
      _focusNodes.clear();

      // Create new controllers
      for (int i = 0; i < _gaps.length; i++) {
        _controllers.add(TextEditingController());
        _focusNodes.add(FocusNode());
      }

      final url = item.audioUrl;

      if (!mounted || myToken != _loadToken) return;

      await _player.stop();
      await _player.release();

      await _player.setSourceUrl(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Timeout');
        },
      );

      if (!mounted || myToken != _loadToken) return;

      await _player.setPlaybackRate(_speed);
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _error = 'Timeout khi tải audio';
          _loading = false;
        });
      }
      return;
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Lỗi: $e';
          _loading = false;
        });
      }
      return;
    }

    if (mounted && myToken == _loadToken) {
      setState(() => _loading = false);
    }
  }

  // ✅ PARSE TEXT THÀNH PARTS
  List<String> _parseTextParts(String text) {
    return text.split(RegExp(r'\{\{.+?\}\}'));
  }

  // ✅ CHECK ĐÁP ÁN VỚI BOTTOM SHEET
  void _checkAnswers() {
    int correct = 0;
    for (int i = 0; i < _gaps.length; i++) {
      final userAnswer = _controllers[i].text.trim().toLowerCase();
      final correctAnswer = _gaps[i].toLowerCase();
      if (userAnswer == correctAnswer) {
        correct++;
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              children: [
                const Icon(Icons.assessment, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                const Text(
                  'Kết quả',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(height: 32),

            // SCORE
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        '$correct/${_gaps.length}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const Text('Đúng'),
                    ],
                  ),
                  Container(width: 1, height: 40, color: Colors.grey),
                  Column(
                    children: [
                      Text(
                        '${(100 * correct / _gaps.length).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Text('Điểm'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // DETAILS
            const Text(
              'Chi tiết:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.3,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: List.generate(_gaps.length, (i) {
                    final userAnswer = _controllers[i].text.trim();
                    final correctAnswer = _gaps[i];
                    final isCorrect = userAnswer.toLowerCase() == correctAnswer.toLowerCase();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isCorrect ? Colors.green : Colors.red,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isCorrect ? Icons.check_circle : Icons.cancel,
                            color: isCorrect ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Câu ${i + 1}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                if (!isCorrect) ...[
                                  Text(
                                    'Bạn nhập: $userAnswer',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                  Text(
                                    'Đáp án: $correctAnswer',
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ] else
                                  Text(
                                    correctAnswer,
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // BUTTONS
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() => _showAnswer = true);
                    },
                    icon: const Icon(Icons.visibility),
                    label: const Text('Xem đáp án'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Đóng'),
                  ),
                ),
              ],
            ),

            // Bottom padding for safe area
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Future<void> _seekRelative(int seconds, Duration currentPosition) async {
    final t = currentPosition + Duration(seconds: seconds);
    final clamped = t < Duration.zero
        ? Duration.zero
        : (t > _duration ? _duration : t);
    await _player.seek(clamped);
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dictation')),
        body: const Center(child: Text('Không có dữ liệu')),
      );
    }

    final item = widget.items[_index];

    return Scaffold(
      appBar: AppBar(
        title: Text('Dictation (${_index + 1}/${widget.items.length})'),
        actions: [
          IconButton(
            icon: Icon(_showAnswer ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _showAnswer = !_showAnswer),
            tooltip: 'Hiện/ẩn đáp án',
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // IMAGE (NẾU CÓ)
              if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                Container(
                  height: 200,
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.imageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported, size: 48),
                      ),
                    ),
                  ),
                ),

              // ✅ TEXT VỚI CHỖ TRỐNG
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildGapFillText(),
                ),
              ),

              // AUDIO CONTROLS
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
                child: StreamBuilder<PlayerState>(
                  stream: _player.onPlayerStateChanged,
                  builder: (context, stateSnapshot) {
                    final playing = stateSnapshot.data == PlayerState.playing;

                    return StreamBuilder<Duration>(
                      stream: _player.onPositionChanged,
                      builder: (context, posSnapshot) {
                        final position = posSnapshot.data ?? Duration.zero;

                        return Column(
                          children: [
                            // SLIDER
                            Row(
                              children: [
                                Text(_fmt(position)),
                                Expanded(
                                  child: Slider(
                                    value: position.inMilliseconds
                                        .clamp(0, _duration.inMilliseconds)
                                        .toDouble(),
                                    max: (_duration.inMilliseconds > 0
                                            ? _duration.inMilliseconds
                                            : 1)
                                        .toDouble(),
                                    onChanged: (_loading || _error != null)
                                        ? null
                                        : (v) => _player
                                            .seek(Duration(milliseconds: v.round())),
                                  ),
                                ),
                                Text(_fmt(_duration)),
                              ],
                            ),

                            // CONTROLS
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.replay_10),
                                  onPressed: (_loading || _error != null)
                                      ? null
                                      : () => _seekRelative(-10, position),
                                ),
                                IconButton(
                                  icon: Icon(
                                    playing ? Icons.pause_circle : Icons.play_circle,
                                    size: 48,
                                  ),
                                  onPressed: (_loading || _error != null)
                                      ? null
                                      : () async {
                                          if (playing) {
                                            await _player.pause();
                                          } else {
                                            await _player.resume();
                                          }
                                        },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.forward_10),
                                  onPressed: (_loading || _error != null)
                                      ? null
                                      : () => _seekRelative(10, position),
                                ),
                                PopupMenuButton<double>(
                                  enabled: !_loading && _error == null,
                                  initialValue: _speed,
                                  onSelected: (v) async {
                                    setState(() => _speed = v);
                                    await _player.setPlaybackRate(v);
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(value: 0.75, child: Text('0.75x')),
                                    PopupMenuItem(value: 1.0, child: Text('1.0x')),
                                    PopupMenuItem(value: 1.25, child: Text('1.25x')),
                                    PopupMenuItem(value: 1.5, child: Text('1.5x')),
                                  ],
                                  child: Chip(
                                    label: Text('${_speed}x'),
                                    backgroundColor: Colors.blue.withOpacity(0.1),
                                  ),
                                ),
                              ],
                            ),

                            // SUBMIT BUTTON
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _checkAnswers,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.all(16),
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text(
                                  'Kiểm tra đáp án',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),

          if (_loading)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),

          if (_error != null)
            Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadCurrent,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),

      // NAVIGATION
      bottomNavigationBar: BottomAppBar(
        child: Row(
          children: [
            IconButton(
              onPressed: (_index > 0 && !_loading)
                  ? () async {
                      setState(() => _index--);
                      await _loadCurrent();
                    }
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            const Spacer(),
            Text(
              '${_index + 1}/${widget.items.length}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            IconButton(
              onPressed: (_index < widget.items.length - 1 && !_loading)
                  ? () async {
                      setState(() => _index++);
                      await _loadCurrent();
                    }
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ BUILD TEXT VỚI CHỖ TRỐNG
  Widget _buildGapFillText() {
    if (_textParts.isEmpty || _gaps.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Đang tải...', style: TextStyle(fontSize: 16)),
        ),
      );
    }

    List<InlineSpan> spans = [];
    
    for (int i = 0; i < _textParts.length; i++) {
      // Add text part
      if (_textParts[i].isNotEmpty) {
        spans.add(TextSpan(
          text: _textParts[i],
          style: const TextStyle(fontSize: 18, height: 2.0, color: Colors.black87),
        ));
      }

      // Add gap (input field)
      if (i < _gaps.length) {
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            constraints: BoxConstraints(
              minWidth: _gaps[i].length * 10.0 + 40,
              maxWidth: 200,
            ),
            child: IntrinsicWidth(
              child: TextField(
                controller: _controllers[i],
                focusNode: _focusNodes[i],
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _showAnswer
                      ? (_controllers[i].text.trim().toLowerCase() == _gaps[i].toLowerCase()
                          ? Colors.green
                          : Colors.red)
                      : Colors.blue,
                ),
                decoration: InputDecoration(
                  hintText: _showAnswer ? _gaps[i] : '___',
                  hintStyle: TextStyle(
                    color: _showAnswer ? Colors.green : Colors.grey,
                    fontWeight: _showAnswer ? FontWeight.bold : FontWeight.normal,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  border: const UnderlineInputBorder(),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
                textAlign: TextAlign.center,
                onSubmitted: (_) {
                  // Move to next field
                  if (i < _focusNodes.length - 1) {
                    _focusNodes[i + 1].requestFocus();
                  } else {
                    // Nếu là field cuối cùng, unfocus để ẩn keyboard
                    FocusScope.of(context).unfocus();
                  }
                },
              ),
            ),
          ),
        ));
      }
    }

    return RichText(
      text: TextSpan(
        children: spans,
        style: const TextStyle(color: Colors.black87),
      ),
    );
  }
}