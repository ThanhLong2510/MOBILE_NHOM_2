import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../models/listening_item.dart';
import '../../../services/cloze_marker_parser.dart';
import '../../../services/listening_repo.dart'; // <-- thêm

class Part1ClozeScreen extends StatefulWidget {
  /// Nếu null, màn sẽ tự load dictation Part 1 từ ListeningRepo
  final List<ListeningItem>? items;
  const Part1ClozeScreen({super.key, this.items});

  @override
  State<Part1ClozeScreen> createState() => _Part1ClozeScreenState();
}

class _Part1ClozeScreenState extends State<Part1ClozeScreen> {
  final _player = AudioPlayer();

  // state dữ liệu
  List<ListeningItem> _items = [];
  bool _loading = true;
  String? _error;

  // state làm bài
  int _index = 0;
  List<ClozePiece> _pieces = [];
  final _controllers = <TextEditingController>[];

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      _items = widget.items ?? await ListeningRepo.loadDictation(1);
      if (_items.isEmpty) {
        throw Exception('Không có dữ liệu cho Part 1');
      }
      _index = 0;
      await _loadCurrent();
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadCurrent() async {
    // dọn controller cũ
    for (final c in _controllers) c.dispose();
    _controllers.clear();

    final it = _items[_index];

    // audio
    try {
      await _player.setUrl(it.audioUrl);
    } catch (_) {
      // bỏ qua lỗi setUrl để vẫn làm phần cloze
    }

    // parse transcript -> pieces
    _pieces = parseClozeWithMarkers(it.transcript);

    // tạo controller cho các blank
    for (final p in _pieces) {
      if (p.isBlank) _controllers.add(TextEditingController());
    }

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _player.dispose();
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Part 1 – Điền từ')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _bootstrap, child: const Text('Thử lại')),
            ],
          ),
        ),
      );
    }

    final it = _items[_index];
    int blankIdx = 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Part 1 – Điền từ (${_index + 1}/${_items.length})'),
        actions: [
          IconButton(
            tooltip: 'Làm lại câu này',
            icon: const Icon(Icons.restart_alt),
            onPressed: _loadCurrent,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if ((it.imageUrl ?? '').isNotEmpty) ...[
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  it.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Text('Không tải được ảnh')),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              IconButton(icon: const Icon(Icons.play_arrow), onPressed: () => _player.play()),
              IconButton(icon: const Icon(Icons.pause), onPressed: () => _player.pause()),
              const Spacer(),
              PopupMenuButton<double>(
                tooltip: 'Tốc độ phát',
                onSelected: (v) => _player.setSpeed(v),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 0.9, child: Text('0.9x')),
                  PopupMenuItem(value: 1.0, child: Text('1.0x')),
                  PopupMenuItem(value: 1.25, child: Text('1.25x')),
                  PopupMenuItem(value: 1.5, child: Text('1.5x')),
                ],
                child: const Icon(Icons.speed),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // transcript + blanks
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 8,
            children: _pieces.map((p) {
              if (!p.isBlank) {
                return Text(p.text, style: const TextStyle(fontSize: 16, height: 1.35));
              }
              final ctrl = _controllers[blankIdx++];
              return ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 90, maxWidth: 160),
                child: TextField(
                  controller: ctrl,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: '_____',
                    border: OutlineInputBorder(),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final (c, t) = _check();
              _showResult(context, c, t);
            },
            child: const Text('Kiểm tra'),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          children: [
            IconButton(
              onPressed: _index > 0
                  ? () async {
                      _index--;
                      await _loadCurrent();
                    }
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            const Spacer(),
            IconButton(
              onPressed: _index < _items.length - 1
                  ? () async {
                      _index++;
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

  /// Trả về (đúng, tổng)
  (int, int) _check() {
    int correct = 0, total = 0, i = 0;
    for (final p in _pieces) {
      if (p.isBlank) {
        total++;
        final user = normalize(_controllers[i++].text);
        final gold = normalize(p.text);
        if (user == gold) correct++;
      }
    }
    return (correct, total);
  }

  void _showResult(BuildContext ctx, int correct, int total) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Kết quả'),
        content: Text('$correct / $total từ đúng'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }
}
