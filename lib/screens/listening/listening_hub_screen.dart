import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/colors.dart';
import '../../models/listening_item.dart';
import '../../services/listening_repo.dart'; // ← IMPORT
import '../listening/dictation/dictation_screen.dart';
import '../listening/dictation_gap_fill_screen.dart';
class ListeningHubScreen extends StatelessWidget {
  const ListeningHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 2,
          title: Text(
            'Listening',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                isScrollable: false,
                labelPadding: EdgeInsets.zero,
                indicatorPadding: EdgeInsets.all(4),
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.white,
                labelStyle: TextStyle(fontWeight: FontWeight.bold),
                tabs: [
                  Tab(text: 'Part'),
                  Tab(text: 'Điền từ'),
                  Tab(text: 'Chép chính tả'),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            _PartTab(),
            _ClozeTab(),
            _DictationTab(),
          ],
        ),
      ),
    );
  }
}

/// Tab 1: Part 1–4
class _PartTab extends StatelessWidget {
  const _PartTab();

  // ✅ HÀM LOAD ITEMS CHO DICTATION
  Future<List<ListeningItem>> _loadItemsForPart(int partNumber) async {
    try {
      print('📥 Loading dictation items for Part $partNumber...');
      
      // ✅ DÙNG METHOD loadDictation TỪ ListeningRepo
      final items = await ListeningRepo.loadDictation(partNumber);
      
      print('✅ Loaded ${items.length} items for Part $partNumber');
      return items;
    } catch (e) {
      print('❌ Error loading dictation for part $partNumber: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = const [
      (p: 1, name: 'Photographs'),
      (p: 2, name: 'Question–Response'),
      (p: 3, name: 'Conversations'),
      (p: 4, name: 'Talks'),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        final it = items[i];
        return Card(
          elevation: 1,
          shadowColor: Colors.black12,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'P${it.p}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            title: Text(
              'Part ${it.p}',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            subtitle: Text(
              it.name,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (it.p == 1)
                  IconButton(
                    tooltip: 'Cloze',
                    icon: const Icon(Icons.edit_note_outlined, size: 22),
                    color: Colors.grey[700],
                    onPressed: () => context.push('/listening/part1/cloze'),
                  ),
                IconButton(
                  tooltip: 'Dictation',
                  icon: const Icon(Icons.mic_none_rounded, size: 22),
                  color: Colors.grey[700],
                  onPressed: () async {
                    // Hiện loading dialog
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    );

                    // Load dictation items
                    final dictationItems = await _loadItemsForPart(it.p);

                    if (!context.mounted) return;

                    // Đóng loading dialog
                    Navigator.pop(context);

                    // Kiểm tra data
                    if (dictationItems.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Không có dữ liệu cho Part ${it.p}'),
                          backgroundColor: Colors.red,
                          duration: const Duration(seconds: 3),
                        ),
                      );
                      return;
                    }

                    // Navigate đến DictationScreen với data
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DictationGapFillScreen(items: dictationItems),
                      ),
                    );
                  },
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 26),
              ],
            ),
            onTap: () => context.push('/listening/part${it.p}/mcq'),
          ),
        );
      },
    );
  }
}

/// Tab 2: Cloze (chỉ Part 1)
class _ClozeTab extends StatelessWidget {
  const _ClozeTab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.icon(
        icon: const Icon(Icons.edit_note_outlined),
        onPressed: () => context.push('/listening/part1/cloze'),
        label: Text(
          'Bắt đầu Cloze – Part 1',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Tab 3: Dictation Part 1–4
class _DictationTab extends StatelessWidget {
  const _DictationTab();

  // ✅ HÀM LOAD ITEMS CHO DICTATION
  Future<List<ListeningItem>> _loadItemsForPart(int partNumber) async {
    try {
      print('📥 Loading dictation items for Part $partNumber...');
      
      // ✅ DÙNG METHOD loadDictation TỪ ListeningRepo
      final items = await ListeningRepo.loadDictation(partNumber);
      
      print('✅ Loaded ${items.length} items for Part $partNumber');
      return items;
    } catch (e) {
      print('❌ Error loading dictation for part $partNumber: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final parts = [1, 2, 3, 4];
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: parts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final p = parts[i];
        return FilledButton.icon(
          icon: const Icon(Icons.mic_none_rounded),
          onPressed: () async {
            // Hiện loading dialog
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => const Center(
                child: CircularProgressIndicator(),
              ),
            );

            // Load dictation items
            final dictationItems = await _loadItemsForPart(p);

            if (!context.mounted) return;

            // Đóng loading dialog
            Navigator.pop(context);

            // Kiểm tra data
            if (dictationItems.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Không có dữ liệu cho Part $p'),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 3),
                ),
              );
              return;
            }

            // Navigate đến DictationScreen với data
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DictationScreen(items: dictationItems),
              ),
            );
          },
          label: Text(
            'Dictation – Part $p',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
        );
      },
    );
  }
}