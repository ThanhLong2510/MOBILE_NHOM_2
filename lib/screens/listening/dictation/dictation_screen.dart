import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import '../../../models/listening_item.dart';
import '../../../services/cloze_marker_parser.dart';

class DictationScreen extends StatefulWidget {
  final List<ListeningItem> items;
  const DictationScreen({super.key, required this.items});

  @override
  State<DictationScreen> createState() => _DictationScreenState();
}

class _DictationScreenState extends State<DictationScreen> {
  final _player = AudioPlayer();
  final _controller = TextEditingController();

  int _index = 0;
  bool _loading = true;
  String? _error;

  Duration _duration = Duration.zero;
  double _speed = 1.0;
  int _loadToken = 0;

  @override
  void initState() {
    super.initState();
    
    // ✅ THÊM VALIDATION
    print('🚀 ===== DICTATION SCREEN INIT =====');
    print('🚀 items.length = ${widget.items.length}');
    
    if (widget.items.isEmpty) {
      print('❌ ITEMS IS EMPTY!');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'Không có dữ liệu bài tập';
          });
        }
      });
      return;
    }
    
    print('🚀 First item URL: ${widget.items[0].audioUrl}');

    _player.onDurationChanged.listen((d) {
      _duration = d;
    });

    _player.setReleaseMode(ReleaseMode.stop);
    _loadCurrent();
  }

  @override
  void dispose() {
    print('💀 DictationScreen disposing...');
    _player.stop();
    _player.release();  // ✅ THÊM release()
    _player.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _preflightAudio(String url) async {
    print('🔍 PREFLIGHT: $url');
    
    final uri = Uri.parse(url);
    http.Response res;

    try {
      print('  → Trying HEAD request...');
      res = await http.head(uri).timeout(const Duration(seconds: 5));
      print('  ✓ HEAD response: ${res.statusCode}');
    } catch (e) {
      print('  → HEAD failed ($e), trying GET with Range...');
      try {
        res = await http
            .get(uri, headers: {'Range': 'bytes=0-1'})
            .timeout(const Duration(seconds: 5));
        print('  ✓ GET response: ${res.statusCode}');
      } catch (e2) {
        print('  ✗ Both HEAD and GET failed');
        throw Exception('Không thể kết nối tới audio URL: $e2');
      }
    }

    final sc = res.statusCode;
    print('  → Status code: $sc');
    
    if (sc < 200 || sc >= 300) {
      throw Exception('HTTP $sc khi tải audio');
    }
    
    final ct = (res.headers['content-type'] ?? '').toLowerCase();
    print('  → Content-Type: $ct');
    
    final ok = ct.startsWith('audio/') || 
               ct.startsWith('application/octet-stream') ||
               ct.isEmpty;
    
    if (!ok && ct.isNotEmpty) {
      throw Exception('Content-Type không hợp lệ: $ct');
    }
    
    print('  ✓ Preflight passed');
  }

  Future<void> _loadCurrent() async {
    print('🎬 ========== _loadCurrent START ==========');
    print('🎬 _index = $_index, items.length = ${widget.items.length}');
    
    final myToken = ++_loadToken;
    if (!mounted) {
      print('❌ Not mounted');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final url = widget.items[_index].audioUrl;
      print('🎵 URL: $url');

      // ✅ BỎ QUA PREFLIGHT HOẶC GIẢM TIMEOUT
      // await _preflightAudio(url); // ← Comment dòng này để test nhanh
      
      if (!mounted || myToken != _loadToken) {
        print('❌ Cancelled');
        return;
      }

      print('🔄 Releasing player...');
      await _player.stop();
      await _player.release();
      
      print('🔄 Setting source URL...');
      await _player.setSourceUrl(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Timeout sau 10s');
        },
      );
      
      print('✅ Source URL set!');
      
      if (!mounted || myToken != _loadToken) {
        print('❌ Cancelled after setSourceUrl');
        return;
      }

      print('🧹 Clearing controller...');
      _controller.clear();
      
      print('⚡ Setting playback rate to $_speed...');
      await _player.setPlaybackRate(_speed);
      
      print('✅ ========== LOADING COMPLETE ==========');
    } on TimeoutException catch (e) {
      print('❌ TIMEOUT: $e');
      if (mounted) {
        setState(() {
          _error = 'Timeout khi tải audio. Kiểm tra kết nối mạng.';
          _loading = false;
        });
      }
      return;
    } catch (e, stack) {
      print('❌ ERROR: $e');
      print('❌ STACK: $stack');
      if (mounted) {
        setState(() {
          _error = 'Lỗi: $e';
          _loading = false;
        });
      }
      return;
    }
    
    if (mounted && myToken == _loadToken) {
      print('🏁 Setting loading = false');
      setState(() => _loading = false);
    }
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
    final h = d.inHours;
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    // ✅ THÊM VALIDATION
    if (widget.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dictation')),
        body: const Center(
          child: Text(
            'Không có dữ liệu bài tập',
            style: TextStyle(fontSize: 16, color: Colors.red),
          ),
        ),
      );
    }

    final item = widget.items[_index];

    return Scaffold(
      appBar: AppBar(
        title: Text('Dictation (${_index + 1}/${widget.items.length})'),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.imageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Text('Không tải được ảnh')),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              StreamBuilder<PlayerState>(
                stream: _player.onPlayerStateChanged,
                builder: (context, stateSnapshot) {
                  final playing = stateSnapshot.data == PlayerState.playing;

                  return StreamBuilder<Duration>(
                    stream: _player.onPositionChanged,
                    builder: (context, posSnapshot) {
                      final currentPosition = posSnapshot.data ?? Duration.zero;

                      return Column(
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(playing ? Icons.pause : Icons.play_arrow),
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
                                tooltip: 'Lùi 10s',
                                icon: const Icon(Icons.replay_10),
                                onPressed: (_loading || _error != null)
                                    ? null
                                    : () => _seekRelative(-10, currentPosition),
                              ),
                              IconButton(
                                tooltip: 'Tiến 10s',
                                icon: const Icon(Icons.forward_10),
                                onPressed: (_loading || _error != null)
                                    ? null
                                    : () => _seekRelative(10, currentPosition),
                              ),
                              const Spacer(),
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
                                child: const Icon(Icons.speed),
                              ),
                            ],
                          ),

                          Row(
                            children: [
                              Text(_fmt(currentPosition)),
                              Expanded(
                                child: Slider(
                                  value: currentPosition.inMilliseconds
                                      .clamp(0, _duration.inMilliseconds)
                                      .toDouble(),
                                  max: (_duration.inMilliseconds > 0
                                          ? _duration.inMilliseconds
                                          : 1)
                                      .toDouble(),
                                  onChanged: (_loading || _error != null)
                                      ? null
                                      : (v) => _player.seek(
                                          Duration(milliseconds: v.round())),
                                ),
                              ),
                              Text(_fmt(_duration)),
                            ],
                          ),
                        ],
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 12),

              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          setState(() => _error = null);
                          _loadCurrent();
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 12),

              TextField(
                controller: _controller,
                minLines: 6,
                maxLines: 12,
                decoration: const InputDecoration(
                  hintText: 'Gõ toàn bộ nội dung bạn nghe được...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              FilledButton(
                onPressed: () {
                  final (c, t) = _scoreDictation(item.transcript, _controller.text);
                  _showResult(context, c, t);
                },
                child: const Text('Chấm điểm'),
              ),
              const SizedBox(height: 12),

              ExpansionTile(
                title: const Text('Xem đáp án (transcript)'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(item.transcript),
                  ),
                ],
              ),
            ],
          ),

          if (_loading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    const Text(
                      'Đang tải audio...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _loading = false;
                          _error = 'Đã hủy tải audio';
                          _loadToken++;
                        });
                      },
                      child: const Text('Hủy'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),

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

  (int, int) _scoreDictation(String gold, String user) {
    final g = normalize(gold)
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    final u = normalize(user)
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    final total = g.length;
    int correct = 0;
    final n = u.length < g.length ? u.length : g.length;
    for (int i = 0; i < n; i++) {
      if (u[i] == g[i]) correct++;
    }
    return (correct, total);
  }

  void _showResult(BuildContext context, int correct, int total) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kết quả'),
        content: Text(
            'Độ chính xác: ${(100 * correct / total).toStringAsFixed(1)}%  ($correct/$total từ)'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}