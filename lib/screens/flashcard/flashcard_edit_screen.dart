import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/flashcard_model.dart';
import '../../services/flashcard_service.dart';
import 'package:translator/translator.dart';
class FlashCardEditScreen extends StatefulWidget {
  final String setId;

  const FlashCardEditScreen({
    Key? key,
    required this.setId,
  }) : super(key: key);

  @override
  State<FlashCardEditScreen> createState() => _FlashCardEditScreenState();
}

class _FlashCardEditScreenState extends State<FlashCardEditScreen> {
  final List<_CardInputController> _controllers = [];
  bool _isSaving = false;
  final GoogleTranslator _translator = GoogleTranslator();
  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // ✅ THÊM THẺ MỚI
  void _addNewCard({String? term, String? definition, String? cardId}) {
    setState(() {
      _controllers.add(_CardInputController(
        term: term,
        definition: definition,
        cardId: cardId,
      ));
    });
  }

  // ✅ XÓA THẺ
  void _removeCard(int index) {
    if (_controllers[index].cardId != null) {
      // Thẻ đã lưu → Xác nhận trước khi xóa
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('🗑️ Xóa thẻ?'),
          content: const Text('Thẻ này đã được lưu. Bạn có chắc muốn xóa?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await FlashCardService.deleteCard(
                    setId: widget.setId,
                    cardId: _controllers[index].cardId!,
                  );
                  setState(() {
                    _controllers[index].dispose();
                    _controllers.removeAt(index);
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✅ Đã xóa thẻ'),
                        backgroundColor: Colors.green,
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
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Xóa'),
            ),
          ],
        ),
      );
    } else {
      // Thẻ mới chưa lưu → Xóa trực tiếp
      setState(() {
        _controllers[index].dispose();
        _controllers.removeAt(index);
      });
    }
  }

  // ✅ LƯU TẤT CẢ THẺ
  Future<void> _saveAllCards() async {
    // Validate
    final validCards = <int>[];
    for (int i = 0; i < _controllers.length; i++) {
      final term = _controllers[i].termController.text.trim();
      final definition = _controllers[i].definitionController.text.trim();
      
      if (term.isNotEmpty && definition.isNotEmpty) {
        validCards.add(i);
      }
    }

    if (validCards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Vui lòng nhập ít nhất 1 thẻ hợp lệ'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      int addedCount = 0;
      int updatedCount = 0;

      for (int i in validCards) {
        final controller = _controllers[i];
        final term = controller.termController.text.trim();
        final definition = controller.definitionController.text.trim();

        if (controller.cardId != null) {
          // Cập nhật thẻ đã có
          await FlashCardService.updateCard(
            setId: widget.setId,
            cardId: controller.cardId!,
            term: term,
            definition: definition,
          );
          updatedCount++;
        } else {
          // Thêm thẻ mới
          await FlashCardService.addCard(
            setId: widget.setId,
            term: term,
            definition: definition,
          );
          addedCount++;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Đã lưu: $addedCount mới, $updatedCount cập nhật',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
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
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // ✅ DỊCH TỰ ĐỘNG TỪ TIẾNG ANH SANG TIẾNG VIỆT
Future<void> _autoTranslate(int index) async {
  final term = _controllers[index].termController.text.trim();

  if (term.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('⚠️ Vui lòng nhập Term trước!'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 2),
      ),
    );
    return;
  }

  // Hiện loading
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 12),
          Text('🌐 Đang dịch...'),
        ],
      ),
      duration: Duration(seconds: 10),
    ),
  );

  try {
    // Gọi API dịch
    final translation = await _translator.translate(term, from: 'en', to: 'vi');

    // Ẩn loading
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }

    if (translation.text.isNotEmpty) {
      // Điền vào ô Definition
      _controllers[index].definitionController.text = translation.text;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Đã dịch: "${translation.text}"'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      throw Exception('Không nhận được kết quả dịch');
    }
  } catch (e) {
    // Ẩn loading
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }

    print('❌ Translation error: $e');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Lỗi dịch: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _controllers.isEmpty ? 'Thêm thẻ' : 'Chỉnh sửa thẻ',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.purple,
        elevation: 0,
        actions: [
          if (_controllers.isNotEmpty)
            TextButton.icon(
              onPressed: _isSaving ? null : _saveAllCards,
              icon: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check, color: Colors.white),
              label: Text(
                'Lưu',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: StreamBuilder<List<FlashCard>>(
        stream: FlashCardService.streamCards(widget.setId),
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ✅ LOAD THẺ ĐÃ LƯU LẦN ĐẦU
          if (snapshot.hasData && _controllers.isEmpty) {
            final existingCards = snapshot.data!;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _controllers.isEmpty) {
                for (var card in existingCards) {
                  _addNewCard(
                    term: card.term,
                    definition: card.definition,
                    cardId: card.id,
                  );
                }
                // Thêm 1 thẻ trống để nhập mới
                _addNewCard();
              }
            });
          }

          return Column(
            children: [
              // Hint
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue[50],
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Nhập từ tiếng Anh, sau đó nhấn 🌐 để tự động dịch',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue[900],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // List cards
              Expanded(
                child: _controllers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.style_outlined, size: 80, color: Colors.grey[300]),
                            const SizedBox(height: 16),
                            Text(
                              'Chưa có thẻ nào',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Nhấn nút "+" bên dưới để thêm',
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _controllers.length,
                        itemBuilder: (context, index) {
                          return _buildCardInput(index);
                        },
                      ),
              ),

              // Add button
              Container(
                padding: const EdgeInsets.all(16),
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
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _addNewCard(),
                    icon: const Icon(Icons.add),
                    label: const Text('Thêm thẻ mới'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.purple,
                      side: const BorderSide(color: Colors.purple, width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCardInput(int index) {
    final controller = _controllers[index];
    final isExisting = controller.cardId != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExisting ? Colors.purple[200]! : Colors.grey[300]!,
          width: isExisting ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isExisting ? Colors.purple[50] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isExisting ? '✏️ ${index + 1}' : '➕ ${index + 1}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isExisting ? Colors.purple : Colors.grey[700],
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _removeCard(index),
                icon: const Icon(Icons.delete_outline),
                color: Colors.red,
                iconSize: 20,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Term input
          Text(
            'TERM (Tiếng Anh)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller.termController,
            decoration: InputDecoration(
              hintText: 'Enter term...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
          ),

          const SizedBox(height: 16),

          // Definition input
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DEFINITION (Tiếng Việt)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              TextButton.icon(
                onPressed: () => _autoTranslate(index),  // ✅ GỌI HÀM DỊCH
                icon: const Icon(Icons.translate, size: 16),
                label: const Text('Tự động dịch'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.purple,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller.definitionController,
            decoration: InputDecoration(
              hintText: 'Nhập nghĩa tiếng Việt...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}

// ✅ HELPER CLASS
class _CardInputController {
  final TextEditingController termController;
  final TextEditingController definitionController;
  final String? cardId;

  _CardInputController({
    String? term,
    String? definition,
    this.cardId,
  })  : termController = TextEditingController(text: term),
        definitionController = TextEditingController(text: definition);

  void dispose() {
    termController.dispose();
    definitionController.dispose();
  }
}