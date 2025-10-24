import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/reading_repo.dart';

class TestSelectionScreen extends StatefulWidget {
  final int part;
  const TestSelectionScreen({Key? key, required this.part}) : super(key: key);

  @override
  State<TestSelectionScreen> createState() => _TestSelectionScreenState();
}

class _TestSelectionScreenState extends State<TestSelectionScreen> {
  late Future<List<Map<String, String>>> _futureTests;

  @override
  void initState() {
    super.initState();
    print('DEBUG: Loading tests for part ${widget.part}');
    _futureTests = ReadingRepo.getAvailableTests(widget.part);
    
    _futureTests.then((tests) {
      print('DEBUG: Found ${tests.length} tests');
      for (var test in tests) {
        print('DEBUG: Test - ID: ${test['id']}, Name: ${test['name']}');
      }
    }).catchError((error) {
      print('DEBUG ERROR: $error');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'), // Quay lại màn hình Home
        ),
        title: Text('Chọn đề cho Part ${widget.part}'),
      ),
      body: FutureBuilder<List<Map<String, String>>>(
        future: _futureTests,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Lỗi: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/reading'),
                    child: const Text('Quay lại'),
                  ),
                ],
              ),
            );
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inbox, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Không có đề thi nào.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/reading'),
                    child: const Text('Quay lại'),
                  ),
                ],
              ),
            );
          }
          
          final tests = snapshot.data!;
          print('DEBUG: Displaying ${tests.length} tests');
          
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: tests.length,
            itemBuilder: (context, index) {
              final test = tests[index];
              final testId = test['id']!;
              
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${index + 1}'),
                  ),
                  title: Text(test['name']!),
                  subtitle: Text('ID: $testId'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    print('DEBUG: Selected test $testId for part ${widget.part}');
                    print('DEBUG: Navigating to /reading/part/${widget.part}/timer?testId=$testId');
                    // SỬ DỤNG context.go() THAY VÌ Navigator.push()
                    context.go('/reading/part/${widget.part}/timer?testId=$testId');
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}