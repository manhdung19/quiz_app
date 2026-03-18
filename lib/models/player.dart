import 'package:cloud_firestore/cloud_firestore.dart';

class Player {
  final String id;
  final String name;
  final int score;
  final bool answeredCurrentQuestion;
  final Timestamp? lastAnswerTime;
  final bool lastAnswerCorrect;

  const Player({
    required this.id,
    required this.name,
    this.score = 0,
    this.answeredCurrentQuestion = false,
    this.lastAnswerTime,
    this.lastAnswerCorrect = false 
  });
  factory Player.fromDoc(DocumentSnapshot doc){
    final data = doc.data() as Map<String,dynamic>;
    return Player(
      id: doc.id,
      name:data['name']?? '',
      score: data['score'] ?? 0,
      answeredCurrentQuestion: data['answeredCurrentQuestion'] ?? false,
      lastAnswerTime: data['lastAnswerTime'],
      lastAnswerCorrect: data['lastAnswerCorrect'] ?? false,
    );
  }

  Map<String,dynamic> toMap() => {
    'name': name,
    'score': score,
    'answeredCurrentQuestion': answeredCurrentQuestion,
    'lastAnswerTime': lastAnswerTime,
    'lastAnswerCorrect': lastAnswerCorrect,
  };
}