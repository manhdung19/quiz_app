import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/room.dart';
import '../models/player.dart';
import '../services/room_service.dart';
import '../services/player_service.dart';

class GameProvider extends ChangeNotifier {
  final _roomService = RoomService();
  final _playerService = PlayerService();
  final _auth = FirebaseAuth.instance;

  Room? currentRoom;
  Player? currentPlayer;
  bool isHost = false;
  bool isLoading = false;
  String? error;

  String? get userId => _auth.currentUser?.uid;

  Future<void> ensureAnonymousAuth() async {
    if (_auth.currentUser ==  null){
      await _auth.signInAnonymously();
    }
  }

  Future<void> createRoom() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await ensureAnonymousAuth();
      currentRoom = await _roomService.createRoom(userId!);
      isHost = true;
    } catch (e) {
      error = 'Không thể tạo phòng: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> joinRoom(String pin, String playerName) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await ensureAnonymousAuth();
      final room = await _roomService.getRoomByPin(pin);
      if (room == null) {
        error = 'Không tìm thấy phòng với mã pin này!';
        return false;
      }
      currentRoom = room;
      isHost = false;
      currentPlayer = await _playerService.joinRoom(room.id, userId!, playerName);
      return true;
    } catch (e){
      error = 'Không thể tham gia phòng: $e';
      return false;
    } finally {
      isLoading = false;
      notifyListeners(); 
    }
  }
  void reset(){
    currentRoom = null;
    currentPlayer = null;
    isHost = false;
    error = null;
    notifyListeners();
  }
}