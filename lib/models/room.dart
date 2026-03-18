import 'package:cloud_firestore/cloud_firestore.dart';

enum RoomStatus {waiting, showingQuestion, showingLeaderboard,finished}

class Room {
  final String id;
  final String pin;
  final String hostId;
  final RoomStatus status;
  final int currentQuestionIndex;
  final Timestamp? createdAt;

  const Room({
    required this.id,
    required this.pin,
    required this.hostId,
    required this.status,
    this.currentQuestionIndex = 0,
    this.createdAt,
  });

  factory Room.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Room(
      id: doc.id,
      pin: data['pin'] ?? '',
      hostId: data['hostId'] ?? '',
      status: _parseStatus(data['status']),
      currentQuestionIndex: data['currentQuestionIndex'] ?? 0,
      createdAt: data['createdAt'],
    );
  }

  // static RoomStatus _parseStatus(String? s) => switch (s) {
  //   'showing_question' => RoomStatus.showingQuestion,
  //   'showing_leaderboard' => RoomStatus.showingLeaderboard,
  //   'finished' => RoomStatus.finished,
  //   _=> RoomStatus.waiting,
  // };

  static RoomStatus _parseStatus(String? value) {
    switch (value) {
      case 'showing_question':
      case 'showingQuestion':
        return RoomStatus.showingQuestion;
      case 'showing_leaderboard':
      case 'showingLeaderboard':
        return RoomStatus.showingLeaderboard;
      case 'finished':
        return RoomStatus.finished;
      default:
        return RoomStatus.waiting;
    }
  }

  static String toFirestoreStatus(RoomStatus status) {
    switch (status) {
      case RoomStatus.waiting:
        return 'waiting';
      case RoomStatus.showingQuestion:
        return 'showing_question';
      case RoomStatus.showingLeaderboard:
        return 'showing_leaderboard';
      case RoomStatus.finished:
        return 'finished';
    }
  }

  Map<String,dynamic> toMap() => {
    'pin': pin,
    'hostId': hostId,
    'status': toFirestoreStatus(status),
    'currentQuestionIndex': currentQuestionIndex,
    'createdAt': createdAt ?? FieldValue.serverTimestamp(),
  };
}