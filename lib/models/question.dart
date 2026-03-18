class Question {
  final String text;
  final List<String> options;
  final int correctIndex;
  final int timeLimit;

  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    this.timeLimit = 20,
  });
}