import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flip_card/flip_card.dart';
import '../../models/flashcard_model.dart';
import '../../services/flashcard_service.dart';
import 'flashcard_edit_screen.dart';
import 'package:flutter_tts/flutter_tts.dart';

class FlashCardStudyScreen extends StatefulWidget {
  final String setId;
  final String setTitle;

  const FlashCardStudyScreen({
    Key? key,
    required this.setId,
    required this.setTitle,
  }) : super(key: key);

  @override
  State<FlashCardStudyScreen> createState() => _FlashCardStudyScreenState();
}

class _FlashCardStudyScreenState extends State<FlashCardStudyScreen> {
  int _currentIndex = 0;
  List<FlashCard> _cards = [];
  bool _showResults = false;
  bool _isLoading = true;
  bool _hasLoadedCards = false;
  
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  // ✅ ĐÁNH DẤU KNOWN
  void _markAsKnown() {
    if (_currentIndex < _cards.length && mounted) {
      print('✅ Mark Known: $_currentIndex -> ${_currentIndex + 1}');
      
      _cards[_currentIndex] = _cards[_currentIndex].copyWith(
        status: CardStatus.known,
      );
      _moveToNext();
    }
  }

  // ✅ ĐÁNH DẤU LEARNING
  void _markAsLearning() {
    if (_currentIndex < _cards.length && mounted) {
      print('❌ Mark Learning: $_currentIndex -> ${_currentIndex + 1}');
      
      _cards[_currentIndex] = _cards[_currentIndex].copyWith(
        status: CardStatus.learning,
      );
      _moveToNext();
    }
  }

  // ✅ CHUYỂN SANG THẺ TIẾP THEO
  void _moveToNext() {
    if (!mounted) return;

    setState(() {
      if (_currentIndex < _cards.length - 1) {
        _currentIndex++;
        print('📄 Moved to card: $_currentIndex');
      } else {
        _showResults = true;
      }
    });
  }

  // ✅ LUYỆN TẬP LẠI NHỮNG THẺ "LEARNING"
  void _practiceStillLearning() {
    if (!mounted) return;

    setState(() {
      _cards = _cards.where((card) => card.status == CardStatus.learning).toList();
      
      for (var i = 0; i < _cards.length; i++) {
        _cards[i] = _cards[i].copyWith(status: CardStatus.unknown);
      }
      
      _currentIndex = 0;
      _showResults = false;
      _hasLoadedCards = true;
    });
  }

  // ✅ RESTART TOÀN BỘ
  void _restartAll() {
    if (!mounted) return;

    setState(() {
      for (var i = 0; i < _cards.length; i++) {
        _cards[i] = _cards[i].copyWith(status: CardStatus.unknown);
      }
      
      _currentIndex = 0;
      _showResults = false;
      _hasLoadedCards = true;
    });
  }

  // ✅ XÓA THẺ
  Future<void> _deleteCard(FlashCard card) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🗑️ Xóa thẻ?'),
        content: Text('Bạn có chắc muốn xóa thẻ "${card.term}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await FlashCardService.deleteCard(
          setId: widget.setId,
          cardId: card.id,
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Đã xóa thẻ'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 1),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Lỗi: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // ✅ SỬA THẺ
  Future<void> _editCard(FlashCard card) async {
    final termController = TextEditingController(text: card.term);
    final definitionController = TextEditingController(text: card.definition);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✏️ Chỉnh sửa thẻ'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: termController,
                decoration: const InputDecoration(
                  labelText: 'Term (Tiếng Anh)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: definitionController,
                decoration: const InputDecoration(
                  labelText: 'Definition (Tiếng Việt)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        await FlashCardService.updateCard(
          setId: widget.setId,
          cardId: card.id,
          term: termController.text.trim(),
          definition: definitionController.text.trim(),
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Đã cập nhật thẻ'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 1),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Lỗi: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }

    termController.dispose();
    definitionController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.setTitle,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.purple,
        elevation: 0,
        actions: [
          // Menu Edit/Delete
          if (_cards.isNotEmpty && !_showResults && _currentIndex < _cards.length)
            PopupMenuButton<String>(
              onSelected: (value) {
                final currentCard = _cards[_currentIndex];
                if (value == 'edit') {
                  _editCard(currentCard);
                } else if (value == 'delete') {
                  _deleteCard(currentCard);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Sửa thẻ hiện tại'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Xóa thẻ hiện tại', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FlashCardEditScreen(setId: widget.setId),
                ),
              );
            },
            icon: const Icon(Icons.add),
            tooltip: 'Thêm thẻ mới',
          ),
        ],
      ),
      body: StreamBuilder<List<FlashCard>>(
        stream: FlashCardService.streamCards(widget.setId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
                  const SizedBox(height: 20),
                  Text(
                    'Lỗi: ${snapshot.error}',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          // ✅ CHỈ LOAD 1 LẦN DUY NHẤT
          if (snapshot.hasData) {
            final newCards = snapshot.data!;
            
            if (!_hasLoadedCards && _cards.isEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _cards = newCards;
                    _isLoading = false;
                    _hasLoadedCards = true;
                  });
                }
              });
            }
          }

          if (_cards.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.style_outlined, size: 100, color: Colors.grey[300]),
                  const SizedBox(height: 20),
                  Text(
                    'Chưa có thẻ nào',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Nhấn nút + để thêm thẻ!',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          if (_currentIndex >= _cards.length) {
            _currentIndex = _cards.length - 1;
          }

          if (_showResults) {
            return _buildResultsScreen();
          }

          return _buildStudyScreen();
        },
      ),
    );
  }

  Widget _buildStudyScreen() {
    final knownCount = _cards.where((c) => c.status == CardStatus.known).length;
    final learningCount = _cards.where((c) => c.status == CardStatus.learning).length;
    final unknownCount = _cards.where((c) => c.status == CardStatus.unknown).length;

    return Column(
      children: [
        // Progress
        Container(
          padding: const EdgeInsets.all(20),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_currentIndex + 1} / ${_cards.length}',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),
                  Row(
                    children: [
                      _buildStatusBadge('✅', knownCount, Colors.green),
                      const SizedBox(width: 8),
                      _buildStatusBadge('❌', learningCount, Colors.orange),
                      const SizedBox(width: 8),
                      _buildStatusBadge('⏸️', unknownCount, Colors.grey),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (_currentIndex + 1) / _cards.length,
                backgroundColor: Colors.grey[200],
                color: Colors.purple,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),

        // Card với animation
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.3, 0.0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOut,
                  )),
                  child: child,
                ),
              );
            },
            child: Container(
              key: ValueKey<int>(_currentIndex),
              child: _buildFlipCard(_cards[_currentIndex]),
            ),
          ),
        ),

        // Buttons
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _markAsLearning,
                  icon: const Icon(Icons.close, size: 28),
                  label: const Text(
                    'Still learning',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _markAsKnown,
                  icon: const Icon(Icons.check, size: 28),
                  label: const Text(
                    'Know',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultsScreen() {
    final knownCount = _cards.where((c) => c.status == CardStatus.known).length;
    final learningCount = _cards.where((c) => c.status == CardStatus.learning).length;
    final percentage = _cards.isEmpty ? 0 : ((knownCount / _cards.length) * 100).round();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.celebration, size: 80, color: Colors.amber),
            ),
            const SizedBox(height: 32),
            Text(
              percentage >= 80 ? '🎉 Impressive!' : '💪 Keep going!',
              style: GoogleFonts.inter(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              percentage >= 80 ? 'Just a bit more to go!' : 'Practice makes perfect!',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: _cards.isEmpty ? 0 : knownCount / _cards.length,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey[200],
                      color: Colors.green,
                    ),
                  ),
                  Center(
                    child: Text(
                      '$percentage%',
                      style: GoogleFonts.inter(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(24),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How you\'re doing',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildStatRow('Know', knownCount, Colors.green),
                  const SizedBox(height: 12),
                  _buildStatRow('Still learning', learningCount, Colors.orange),
                  const SizedBox(height: 12),
                  _buildStatRow('Terms left', 0, Colors.grey),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (learningCount > 0) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _practiceStillLearning,
                  icon: const Icon(Icons.replay),
                  label: Text('Focus on $learningCount Still learning card${learningCount > 1 ? 's' : ''}'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _restartAll,
                icon: const Icon(Icons.refresh),
                label: const Text('Restart Flashcards'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.purple,
                  side: const BorderSide(color: Colors.purple),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('← Quay lại danh sách'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, int count, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          ],
        ),
        Text(
          count.toString(),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String emoji, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 4),
          Text(
            count.toString(),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildFlipCard(FlashCard card) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: FlipCard(
          direction: FlipDirection.HORIZONTAL,
          front: _buildCardFace(
            text: card.term,
            label: 'TERM',
            color: Colors.purple,
            isBack: false,
          ),
          back: _buildCardFace(
            text: card.definition,
            label: 'DEFINITION',
            color: Colors.orange,
            isBack: true,
          ),
        ),
      ),
    );
  }

  Widget _buildCardFace({
    required String text,
    required String label,
    required Color color,
    required bool isBack,
  }) {
    return Container(
      width: double.infinity,
      height: 400,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          if (!isBack)
            Positioned(
              top: 20,
              right: 20,
              child: GestureDetector(
                onTap: () => _flutterTts.speak(text),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.volume_up, color: Colors.white, size: 24),
                ),
              ),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Text(
                text,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.touch_app, color: Colors.white.withOpacity(0.6), size: 20),
                const SizedBox(width: 8),
                Text(
                  isBack ? 'Tap to see term' : 'Tap to see definition',
                  style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}