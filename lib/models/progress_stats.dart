class ProgressStats {
  final int done;
  final int total;
  final int correct;
  const ProgressStats({required this.done, required this.total, required this.correct});
  double get accuracy => done == 0 ? 0.0 : correct / done;
  static const zero = ProgressStats(done: 0, total: 0, correct: 0);
}
