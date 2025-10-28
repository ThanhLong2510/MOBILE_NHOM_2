import 'package:flutter/material.dart';
import '../../services/vocabulary_service.dart';

class VocabularyListScreen extends StatefulWidget {
  final String topicId;
  final String topicTitle;
  final Color topicColor;

  const VocabularyListScreen({
    Key? key,
    required this.topicId,
    required this.topicTitle,
    required this.topicColor,
  }) : super(key: key);

  @override
  State<VocabularyListScreen> createState() => _VocabularyListScreenState();
}

class _VocabularyListScreenState extends State<VocabularyListScreen> {
  List<VocabularyWordLocal> _words = [];

  @override
  void initState() {
    super.initState();
    VocabularyService.initTTS();
    _loadWords();
  }

  void _loadWords() {
    setState(() {
      _words = VocabularyService.getVocabularyByTopic(widget.topicId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.topicTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: widget.topicColor,
        elevation: 0,
      ),
      body: _words.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Chưa có từ vựng nào',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Thêm từ vào vocabulary_data.dart',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _words.length,
              itemBuilder: (context, index) {
                return _buildVocabularyCard(_words[index]);
              },
            ),
    );
  }

  Widget _buildVocabularyCard(VocabularyWordLocal word) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Word + Speaker Icon
            Row(
              children: [
                // Word
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word.word,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        word.phonetic,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),

                // 🔊 Speaker Icon
                Container(
                  decoration: BoxDecoration(
                    color: widget.topicColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    onPressed: () => VocabularyService.speak(word.word),
                    icon: const Icon(Icons.volume_up),
                    iconSize: 28,
                    color: widget.topicColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Type badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getTypeColor(word.type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getTypeIcon(word.type),
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    word.type,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _getTypeColor(word.type),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Meaning
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.translate,
                  size: 20,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    word.meaning,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Example
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.format_quote,
                        size: 18,
                        color: Colors.grey[700],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Example',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    word.example,
                    style: const TextStyle(
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    word.exampleTranslation,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper functions
  String _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'noun':
        return '📦';
      case 'verb':
        return '⚡';
      case 'adjective':
        return '🎨';
      case 'adverb':
        return '🚀';
      default:
        return '📝';
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'noun':
        return const Color(0xFF2196F3);
      case 'verb':
        return const Color(0xFF4CAF50);
      case 'adjective':
        return const Color(0xFFFF9800);
      case 'adverb':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFF607D8B);
    }
  }

  @override
  void dispose() {
    VocabularyService.stop();
    super.dispose();
  }
}