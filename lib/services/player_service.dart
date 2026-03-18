import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/player.dart';

class PlayerService {
  final _db = FirebaseFirestore.instance;

  Future<Player> joinRoom(String roomId, String playerId, String name) async {
    final ref = _db.collection('rooms').doc(roomId).collection('players').doc(playerId);
    final playerData = {
      'name': name,
      'score': 0,
      'answeredCurrentQuestion': false,
      'lastAnswerCorrect': false,
      'lastAnswerTime': null,
    };
    await ref.set(playerData);
    final doc = await ref.get();
    return Player.fromDoc(doc);
  }

  Stream<List<Player>> watchPlayers(String roomId){
    return _db
        .collection('rooms')
        .doc(roomId)
        .collection('players')
        .orderBy('score', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Player.fromDoc).toList());
  }

  Future<void> submitAnswer({
    required String roomId,
    required String playerId,
    required bool isCorrect,
    required int pointsEarned,
  }) async {
    final ref = _db
        .collection('rooms')
        .doc(roomId)
        .collection('players')
        .doc(playerId);

    await ref.update({
      'answeredCurrentQuestion': true,
      'lastAnswerCorrect': isCorrect,
      'lastAnswerTime': FieldValue.serverTimestamp(),
      'score': FieldValue.increment(pointsEarned),
    });
  }

  Future<void> leaveRoom(String roomId, String playerId){
    return _db
        .collection('rooms')
        .doc(roomId)
        .collection('players')
        .doc(playerId)
        .delete();
  }
} 