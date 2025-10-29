import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/note_model.dart';
import '../services/note_service.dart';
import 'widgets/note_card.dart';
import 'add_note_screen.dart';

class NotebookScreen extends StatefulWidget {
  const NotebookScreen({Key? key}) : super(key: key);

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  final NoteService _noteService = NoteService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedTag;
  bool _showOnlyImportant = false;

  // ✅ TAGS CẤP 1 (Hiển thị chính)
  final List<String> _mainTags = [
    'Từ vựng',
    'Ngữ pháp',
    '🎧 Listening',
    '📄 Reading',
    '💡 Mẹo làm bài',
  ];

  // ✅ SUB-TAGS (Listening & Reading)
  final Map<String, List<String>> _subTags = {
    '🎧 Listening': [
      'Part 1 - Photos',
      'Part 2 - Q&A',
      'Part 3 - Conversations',
      'Part 4 - Talks',
    ],
    '📄 Reading': [
      'Part 5 - Incomplete Sentences',
      'Part 6 - Text Completion',
      'Part 7 - Reading Comprehension',
    ],
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ✅ Hiển thị Bottom Sheet chọn Part
  void _showSubTagsSheet(String mainTag) {
    final subTagList = _subTags[mainTag] ?? [];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    mainTag,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              // Nút "Tất cả Listening/Reading"
              ListTile(
                leading: const Icon(Icons.all_inclusive, color: Colors.blue),
                title: Text('Tất cả $mainTag'),
                onTap: () {
                  setState(() {
                    _selectedTag = mainTag;
                  });
                  Navigator.pop(context);
                },
              ),
              const Divider(),
              // Danh sách các Part
              ...subTagList.map((subTag) => ListTile(
                    leading: const Icon(Icons.bookmark_outline),
                    title: Text(subTag),
                    onTap: () {
                      setState(() {
                        _selectedTag = subTag;
                      });
                      Navigator.pop(context);
                    },
                  )),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('📝 Sổ Tay Của Tôi'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(
              _showOnlyImportant ? Icons.star : Icons.star_border,
              color: _showOnlyImportant ? Colors.yellow : Colors.white,
            ),
            onPressed: () {
              setState(() {
                _showOnlyImportant = !_showOnlyImportant;
              });
            },
            tooltip: 'Chỉ hiện ghi chú quan trọng',
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '🔍 Tìm kiếm...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // ✅ FILTER TAGS CẤP 1
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                // Nút "Tất cả"
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('Tất cả'),
                    selected: _selectedTag == null,
                    onSelected: (selected) {
                      setState(() {
                        _selectedTag = null;
                      });
                    },
                  ),
                ),
                // Các tag chính
                ..._mainTags.map((tag) {
                  final hasSubTags = _subTags.containsKey(tag);
                  final isSelected = _selectedTag == tag ||
                      (_subTags[tag]?.contains(_selectedTag) ?? false);

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(tag),
                          if (hasSubTags) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_drop_down,
                              size: 18,
                              color: isSelected ? Colors.blue[900] : Colors.grey,
                            ),
                          ],
                        ],
                      ),
                      selected: isSelected,
                      selectedColor: Colors.blue[100],
                      onSelected: (selected) {
                        if (hasSubTags) {
                          // Có sub-tags → Hiện bottom sheet
                          _showSubTagsSheet(tag);
                        } else {
                          // Không có sub-tags → Chọn luôn
                          setState(() {
                            _selectedTag = selected ? tag : null;
                          });
                        }
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

          // Hiển thị tag đang chọn
          if (_selectedTag != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.blue[50],
              child: Row(
                children: [
                  const Icon(Icons.filter_alt, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    'Lọc: $_selectedTag',
                    style: TextStyle(
                      color: Colors.blue[900],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      setState(() {
                        _selectedTag = null;
                      });
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

          const Divider(height: 1),

          // Danh sách ghi chú
          Expanded(
            child: _buildNoteList(userId),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddNoteScreen(),
            ),
          );
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
        tooltip: 'Thêm ghi chú mới',
      ),
    );
  }

  Widget _buildNoteList(String userId) {
    if (userId.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Bạn cần đăng nhập\nđể sử dụng Sổ Tay',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Quay lại'),
            ),
          ],
        ),
      );
    }

    return StreamBuilder<List<NoteModel>>(
      stream: _showOnlyImportant
          ? _noteService.getImportantNotes(userId)
          : _noteService.getUserNotes(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          final error = snapshot.error.toString();
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    '❌ Lỗi Firestore',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    error.contains('permission-denied')
                        ? 'Lỗi quyền truy cập!\n\nVui lòng kiểm tra Firestore Rules'
                        : 'Lỗi: $error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {});
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }

        var notes = snapshot.data ?? [];

        // ✅ Lọc theo search query
        if (_searchQuery.isNotEmpty) {
          notes = notes
              .where((note) =>
                  note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  note.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  note.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase())))
              .toList();
        }

        // ✅ Lọc theo tag (hỗ trợ cả main tag lẫn sub tag)
        if (_selectedTag != null) {
          final subTagList = _subTags[_selectedTag];

          notes = notes.where((note) {
            if (subTagList != null) {
              // Nếu chọn main tag (VD: Listening) → Hiện tất cả Part 1-4
              return note.tags.any((tag) => subTagList.contains(tag));
            } else {
              // Nếu chọn sub tag (VD: Part 1) → Chỉ hiện Part 1
              return note.tags.contains(_selectedTag);
            }
          }).toList();
        }

        if (notes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _searchQuery.isNotEmpty || _selectedTag != null
                      ? Icons.search_off
                      : Icons.note_add,
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  _searchQuery.isNotEmpty || _selectedTag != null
                      ? 'Không tìm thấy ghi chú nào'
                      : 'Chưa có ghi chú nào\nNhấn nút + để thêm mới',
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notes.length,
          itemBuilder: (context, index) {
            return NoteCard(note: notes[index]);
          },
        );
      },
    );
  }
}