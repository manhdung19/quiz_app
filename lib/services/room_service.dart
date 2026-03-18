import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room.dart';

class RoomService {
  final _db = FirebaseFirestore.instance;

  String _generatePin() {
    final rand = Random();
    return List.generate(6, (_) => rand.nextInt(10)).join();
  }

  Future<Room> createRoom(String hostId) async {
    final pin = _generatePin();
    final docRef = await _db.collection('rooms').add({
      'pin': pin,
      'hostId': hostId,
      'status': Room.toFirestoreStatus(RoomStatus.waiting),
      'currentQuestionIndex': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    final doc = await docRef.get();
    return Room.fromDoc(doc);
  }

  Future<Room?> getRoomByPin(String pin) async {
    final query = await _db
        .collection('rooms')
        .where('pin', isEqualTo: pin)
        .where('status', isEqualTo: 'waiting')
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    return Room.fromDoc(query.docs.first);
  }

  Stream<Room> watchRoom(String roomId) {
    return _db
        .collection('rooms')
        .doc(roomId)
        .snapshots()
        .map((doc) => Room.fromDoc(doc));
  }

  Future<void> updateStatus(String roomId, RoomStatus status) {
    return _db.collection('rooms').doc(roomId).update({'status': Room.toFirestoreStatus(status)});
  }

  Future<void> startGame(String roomId) async {
    await _db.collection('rooms').doc(roomId).update({
      'status': Room.toFirestoreStatus(RoomStatus.showingQuestion),
      'currentQuestionIndex': 0,
    });
  }

    Future<void> showLeaderboard(String roomId) async {
    await updateStatus(roomId, RoomStatus.showingLeaderboard);
  }

  Future<void> finishGame(String roomId) async {
    await updateStatus(roomId, RoomStatus.finished);
  }


  Future<void> nextQuestion(String roomId, int nextIndex) async {
    final batch = _db.batch();
    final roomRef = _db.collection('rooms').doc(roomId);

    //Cập nhật câu hỏi tiếp theo
    batch.update(roomRef, {
      'currentQuestionIndex': nextIndex,
      'status': Room.toFirestoreStatus(RoomStatus.showingQuestion),
    });

    //Reset trạng thái trả lời của player
    final players = await roomRef.collection('players').get();
    for (final player in players.docs) {
      batch.update(player.reference, {
        'answeredCurrentQuestion': false,
        'lastAnswerCorrect': false,
        'lastAnswerTime': null,
      });
    }

    await batch.commit();
  }
}
