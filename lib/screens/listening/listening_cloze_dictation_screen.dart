// lib/screens/listening/listening_cloze_dictation_screen.dart

import 'package:flutter/material.dart';

class ListeningClozeDictationScreen extends StatefulWidget {
  final int partNumber;
  final String modeTitle;
  final String testId; // Sẽ nhận 'Nghe điền từ' hoặc 'Nghe chép chính tả'

  const ListeningClozeDictationScreen({
    Key? key,
    required this.partNumber,
    required this.modeTitle,
    required this.testId,
  }) : super(key: key);

  @override
  _ListeningClozeDictationScreenState createState() => _ListeningClozeDictationScreenState();
}

class _ListeningClozeDictationScreenState extends State<ListeningClozeDictationScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _isPlaying = false;
  
  // Dữ liệu mẫu, bạn sẽ thay bằng dữ liệu thật từ service/repo
  final String sampleTranscript = "The man is ______ a picture on the wall.";
  final String sampleAudioUrl = "YOUR_AUDIO_URL_HERE"; // URL file audio

  @override
  void initState() {
    super.initState();
    // TODO: Load dữ liệu câu hỏi, audio, transcript cho partNumber tương ứng
  }

  void _toggleAudio() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    // TODO: Thêm logic play/pause audio thật ở đây
    if (_isPlaying) {
      print('Playing audio...');
    } else {
      print('Pausing audio...');
    }
  }

  void _checkAnswer() {
    // TODO: Thêm logic kiểm tra câu trả lời của người dùng
    print('User answer: ${_textController.text}');
    // Ví dụ: if (_textController.text.toLowerCase() == 'hanging') { ... }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kiểm tra đáp án: ${_textController.text}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.modeTitle), // Hiển thị tên chế độ một cách linh hoạt
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Câu hỏi 1 - Part ${widget.partNumber}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey[700]),
            ),
            const SizedBox(height: 30),

            // Cụm điều khiển audio
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(_isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled),
                    iconSize: 50,
                    color: Theme.of(context).primaryColor,
                    onPressed: _toggleAudio,
                  ),
                  // Thêm thanh progress bar cho audio nếu muốn
                ],
              ),
            ),
            const SizedBox(height: 40),
            
            // Hiển thị transcript có chỗ trống
            Text(
              sampleTranscript.replaceAll("______", ".........."), // Hiển thị dấu chấm thay cho gạch dưới
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic, color: Colors.black54),
            ),
            const SizedBox(height: 20),

            // Ô nhập liệu
            TextField(
              controller: _textController,
              decoration: InputDecoration(
                labelText: 'Nhập đáp án của bạn',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),

            // Nút kiểm tra
            ElevatedButton.icon(
              icon: Icon(Icons.check_circle_outline),
              label: Text('Kiểm tra', style: TextStyle(fontSize: 18)),
              onPressed: _checkAnswer,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}