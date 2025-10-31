import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import '../../config/colors.dart';
import '../../models/listening_passage.dart';
import '../../services/listening_repo.dart';

class ListeningClozeScreen extends StatefulWidget {
  final int partNumber;
  final String testId;

  const ListeningClozeScreen({
    super.key,
    required this.partNumber,
    required this.testId,
  });

  @override
  State<ListeningClozeScreen> createState() => _ListeningClozeScreenState();
}

class _ListeningClozeScreenState extends State<ListeningClozeScreen> {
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
      appBar: AppBar(title: Text('Luyện tập điền từ Part ${widget.partNumber}')),
      body: FutureBuilder<List<ListeningPassage>>(
        future: _futurePassages,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Không thể tải dữ liệu.'));
          }
          return ClozeInterface(passage: snapshot.data!.first);
        },
      ),
    );
  }
}

class ClozeInterface extends StatefulWidget {
  final ListeningPassage passage;
  const ClozeInterface({super.key, required this.passage});

  @override
  State<ClozeInterface> createState() => _ClozeInterfaceState();
}

class _ClozeInterfaceState extends State<ClozeInterface> {
  final _audioPlayer = AudioPlayer();
  double _playbackSpeed = 1.0;
  bool _isFlagged = false;
  
  List<List<TextEditingController>> _controllers = [];
  List<List<String>> _correctAnswers = [];
  List<List<bool?>> _results = [];
  bool _hasChecked = false;
  bool _showCorrectAnswers = false;
  late List<String> _displayTranscripts;

  @override
  void initState() {
    super.initState();
    _loadAudio();
    _initializeAndParseTranscripts();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    for (var list in _controllers) {
      for (var controller in list) {
        controller.dispose();
      }
    }
    super.dispose();
  }
  
  void _initializeAndParseTranscripts() {
    if (widget.passage.transcripts != null && widget.passage.transcripts!.isNotEmpty) {
      _displayTranscripts = widget.passage.transcripts!;
    } else if (widget.passage.transcript != null && widget.passage.transcript!.isNotEmpty) {
      _displayTranscripts = [widget.passage.transcript!];
    } else {
      _displayTranscripts = [];
    }

    if (_displayTranscripts.isEmpty) return;

    _controllers = List.generate(_displayTranscripts.length, (_) => []);
    _correctAnswers = List.generate(_displayTranscripts.length, (_) => []);
    _results = List.generate(_displayTranscripts.length, (_) => []);

    final regex = RegExp(r'\{\{(.*?)\}\}');
    for (int i = 0; i < _displayTranscripts.length; i++) {
      final matches = regex.allMatches(_displayTranscripts[i]);
      if (matches.isEmpty) {
        _correctAnswers[i].add('');
        _controllers[i].add(TextEditingController());
      } else {
        for (var match in matches) {
          final String answer = match.group(1)!;
          _correctAnswers[i].add(answer);
          _controllers[i].add(TextEditingController());
        }
      }
      _results[i] = List<bool?>.filled(_correctAnswers[i].length, null);
    }
    setState(() {});
  }

  Future<void> _loadAudio() async {
    final audioUrl = widget.passage.audioUrl;
    if (audioUrl.isNotEmpty) {
      try {
        final source = audioUrl.startsWith('http')
            ? AudioSource.uri(Uri.parse(audioUrl))
            : AudioSource.asset(audioUrl);
        await _audioPlayer.setAudioSource(source, preload: true);
      } catch (e) {
        print("Lỗi tải audio: $e");
      }
    }
  }

  String _formatDuration(Duration d) {
    d ??= Duration.zero;
    return d.toString().split('.').first.padLeft(8, "0").substring(3);
  }

  void _toggleCheckAnswers() {
    setState(() {
      _hasChecked = !_hasChecked;
      _showCorrectAnswers = false; // Luôn ẩn đáp án khi bật/tắt kiểm tra

      if (_hasChecked) {
        // Nếu bật kiểm tra, tính toán kết quả
        for (int i = 0; i < _controllers.length; i++) {
          for (int j = 0; j < _controllers[i].length; j++) {
            bool isCorrect = _controllers[i][j].text.trim().toLowerCase() == _correctAnswers[i][j].toLowerCase();
            _results[i][j] = isCorrect;
          }
        }
      } else {
        // Nếu tắt kiểm tra (Làm lại), reset lại kết quả
        for (int i = 0; i < _results.length; i++) {
          _results[i] = List<bool?>.filled(_correctAnswers[i].length, null);
        }
      }
    });
  }

  void _toggleFlag() {
    setState(() {
      _isFlagged = !_isFlagged;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                if (widget.passage.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: widget.passage.imageUrl!.startsWith('http') 
                        ? Image.network(widget.passage.imageUrl!)
                        : Image.asset(widget.passage.imageUrl!),
                  ),
                const SizedBox(height: 16),
                _buildAudioControls(),
                const SizedBox(height: 24),
                ...List.generate(_displayTranscripts.length, (index) {
                  return _buildSentenceCloze(index);
                }),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0,-5))]
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                icon: Icon(_hasChecked ? Icons.edit_note_outlined : Icons.check_circle_outline),
                label: Text(_hasChecked ? 'Sửa lại bài' : 'Kiểm tra đáp án'),
                onPressed: _toggleCheckAnswers,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              if (_hasChecked)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: OutlinedButton.icon(
                    icon: Icon(_showCorrectAnswers ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    label: Text(_showCorrectAnswers ? 'Ẩn đáp án đúng' : 'Hiện đáp án đúng'),
                    onPressed: () {
                      setState(() {
                        _showCorrectAnswers = !_showCorrectAnswers;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Theme.of(context).primaryColor),
                    ),
                  ),
                )
            ],
          ),
        )
      ],
    );
  }

  Widget _buildSentenceCloze(int sentenceIndex) {
    final transcript = _displayTranscripts[sentenceIndex];
    final regex = RegExp(r'\{\{.*?\}\}');
    final parts = transcript.split(regex);
    int controllerIndex = 0;
    
    // ✅ TÍNH TOÁN KẾT QUẢ CỦA CẢ CÂU
    bool? sentenceHasError;
    if (_hasChecked && _results.isNotEmpty && sentenceIndex < _results.length) {
      // Kiểm tra xem có ô nào SAI không
      bool hasWrongAnswer = _results[sentenceIndex].any((result) => result == false);
      // Kiểm tra xem TẤT CẢ đều ĐÚNG không
      bool allCorrect = _results[sentenceIndex].every((result) => result == true);
      
      if (allCorrect) {
        sentenceHasError = false; // Tất cả đúng → hiện dấu tích xanh
      } else if (hasWrongAnswer) {
        sentenceHasError = true;  // Có ít nhất 1 sai → hiện dấu X đỏ
      } else {
        sentenceHasError = null;  // Chưa điền đủ → không hiện gì
      }
    }
    
    // ✅ MÀU VIỀN CARD
    Color cardBorderColor = Colors.grey.shade300;
    if (sentenceHasError != null) {
      cardBorderColor = sentenceHasError ? Colors.red : Colors.green;
    }

    // ✅ TẠO NỘI DUNG CÂU VỚI TEXTFIELD
    List<InlineSpan> children = [];
    for (int i = 0; i < parts.length; i++) {
      children.add(TextSpan(text: parts[i]));
      
      if (i < parts.length - 1) {
        final int currentControllerIndex = controllerIndex;
        
        // Lấy kết quả của ô này
        bool? result;
        if (_results.isNotEmpty && 
            sentenceIndex < _results.length && 
            currentControllerIndex < _results[sentenceIndex].length) {
          result = _results[sentenceIndex][currentControllerIndex];
        }
        
        // Tính độ rộng textfield
        double fieldWidth = 100;
        if (_correctAnswers.isNotEmpty && 
            sentenceIndex < _correctAnswers.length && 
            currentControllerIndex < _correctAnswers[sentenceIndex].length) {
          fieldWidth = _correctAnswers[sentenceIndex][currentControllerIndex].length * 9.0 + 20;
        }
        
        // TextField
        children.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: SizedBox(
              width: fieldWidth,
              child: TextField(
                controller: _controllers.isNotEmpty && 
                            sentenceIndex < _controllers.length && 
                            currentControllerIndex < _controllers[sentenceIndex].length
                    ? _controllers[sentenceIndex][currentControllerIndex]
                    : null,
                readOnly: _hasChecked,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.only(bottom: 2),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: _hasChecked 
                          ? (result == true ? Colors.green : (result == false ? Colors.red : Colors.grey))
                          : Colors.grey,
                      width: 1.5
                    )
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.primary, width: 2)
                  ),
                ),
              ),
            ),
          ),
        );
        
        // ✅ HIỆN ĐÁP ÁN ĐÚNG (chỉ khi bật "Hiện đáp án đúng" và ô này SAI)
        if (_hasChecked && 
            _showCorrectAnswers && 
            result == false &&
            _correctAnswers.isNotEmpty && 
            sentenceIndex < _correctAnswers.length && 
            currentControllerIndex < _correctAnswers[sentenceIndex].length) {
          children.add(
            TextSpan(
              text: ' (${_correctAnswers[sentenceIndex][currentControllerIndex]})',
              style: TextStyle(
                color: Colors.green.shade700,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic
              ),
            )
          );
        }
        controllerIndex++;
      }
    }

    // ✅ CARD VỚI ICON BÊN PHẢI
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: cardBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(12)
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ CHỮ CÁI (A, B, C...) nếu có nhiều câu
            if (_displayTranscripts.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 4.0, right: 8.0),
                child: Text(
                  '${String.fromCharCode(65 + sentenceIndex)}. ',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            
            // ✅ NỘI DUNG CÂU
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    color: Colors.black87,
                    height: 1.8
                  ),
                  children: children,
                ),
              ),
            ),
            
            // ✅ ICON KẾT QUẢ (✓ hoặc ✗)
            if (_hasChecked && sentenceHasError != null)
              Padding(
                padding: const EdgeInsets.only(left: 12.0, top: 4.0),
                child: Icon(
                  sentenceHasError 
                      ? Icons.close_rounded  // ✅ DẤU X KHI SAI
                      : Icons.check_rounded,  // ✅ DẤU TÍCH KHI ĐÚNG
                  color: sentenceHasError ? Colors.red : Colors.green,
                  size: 28,
                ),
              )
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
                IconButton(
                  icon: Icon(_isFlagged ? Icons.flag : Icons.flag_outlined),
                  color: _isFlagged ? Colors.amber.shade700 : Colors.grey,
                  onPressed: _toggleFlag,
                  tooltip: 'Đánh dấu',
                ),
                StreamBuilder<PlayerState>(
                  stream: _audioPlayer.playerStateStream,
                  builder: (context, snapshot) {
                    final playerState = snapshot.data;
                    final processingState = playerState?.processingState;
                    final playing = playerState?.playing;
                    if (processingState == ProcessingState.loading || processingState == ProcessingState.buffering) {
                      return const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3));
                    }
                    if (playing != true) {
                      return IconButton(icon: const Icon(Icons.play_arrow_rounded), iconSize: 40, color: AppColors.primary, onPressed: _audioPlayer.play);
                    } else if (processingState != ProcessingState.completed) {
                      return IconButton(icon: const Icon(Icons.pause_rounded), iconSize: 40, color: AppColors.primary, onPressed: _audioPlayer.pause);
                    } else {
                      return IconButton(icon: const Icon(Icons.replay_rounded), iconSize: 40, color: AppColors.primary, onPressed: () => _audioPlayer.seek(Duration.zero));
                    }
                  },
                ),
                PopupMenuButton<double>(
                  onSelected: (speed) {
                    setState(() => _playbackSpeed = speed);
                    _audioPlayer.setSpeed(speed);
                  },
                  itemBuilder: (context) => [0.5, 1.0, 1.25, 1.5].map((speed) => PopupMenuItem(value: speed, child: Text('${speed}x'))).toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(20)),
                    child: Text('${_playbackSpeed}x', style: const TextStyle(fontWeight: FontWeight.bold)),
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
                        max: duration.inSeconds.toDouble().clamp(0.0, double.infinity),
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
}