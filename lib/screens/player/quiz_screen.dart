import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quiz_app/models/question.dart';
import '../../data/question.dart';
import '../../models/room.dart';
import '../../providers/game_provider.dart';
import '../../services/sfx_service.dart';
import '../leaderboard_screen.dart';
import '../../services/player_service.dart';
import '../../services/room_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _playerService = PlayerService();

  Timer? _timer;
  int _remainingSeconds = 0;
  int? _activeQuestionIndex;
  bool _timeUp = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    _remainingSeconds = seconds;
    _timeUp = false;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds <= 1) {
        setState(() {
          _remainingSeconds = 0;
          _timeUp = true;
        });
        timer.cancel();
        return;
      }

      setState(() {
        _remainingSeconds--;
      });
    });
  }

  void _syncTimerForQuestion({
    required RoomStatus status,
    required int questionIndex,
    required int timeLimit,
    required bool alreadyAnswered,
  }) {
    if (status != RoomStatus.showingQuestion) {
      _timer?.cancel();
      return;
    }

    final isNewQuestion = _activeQuestionIndex != questionIndex;
    if (isNewQuestion) {
      _activeQuestionIndex = questionIndex;
      _startTimer(timeLimit);
    }

    if (alreadyAnswered) {
      _timer?.cancel();
    }
  }

  Future<void> _submitAnswer({
    required String roomId,
    required String playerId,
    required Question question,
    required int selectedIndex,
    required int remainingSeconds,
  }) async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    final isCorrect = selectedIndex == question.correctIndex;
    final points = isCorrect ? (100 + (remainingSeconds * 5)) : 0;
    try {
      await _playerService.submitAnswer(
        roomId: roomId,
        playerId: playerId,
        isCorrect: isCorrect,
        pointsEarned: points,
      );
      if (isCorrect) {
        await SfxService.playCorrect();
      } else {
        await SfxService.playWrong();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Khong the gui cau tra loi: $e')),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final room = provider.currentRoom;
    final me = provider.currentPlayer;

    if (room == null || me == null) {
      return const Scaffold(
        body: Center(child: Text('Khong tim thay du lieu phong/nguoi choi')),
      );
    }

    return StreamBuilder<Room>(
      stream: RoomService().watchRoom(room.id),
      builder: (context, roomSnapshot) {
        if (!roomSnapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final liveRoom = roomSnapshot.data!;

        if (liveRoom.status == RoomStatus.finished) {
          return const Scaffold(
            body: Center(
              child: Text(
                'Game da ket thuc',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ),
          );
        }

        if (liveRoom.status == RoomStatus.showingLeaderboard) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Bang xep hang'),
              centerTitle: true,
            ),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: LeaderboardScreen(roomId: liveRoom.id, compact: true),
            ),
          );
        }

        final index = liveRoom.currentQuestionIndex;
        final hasQuestion = index >= 0 && index < kQuestion.length;

        if (!hasQuestion) {
          return const Scaffold(
            body: Center(child: Text('Khong tim thay cau hoi hien tai')),
          );
        }

        final question = kQuestion[index];

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('rooms')
              .doc(liveRoom.id)
              .collection('players')
              .doc(me.id)
              .snapshots(),
          builder: (context, meSnapshot) {
            bool alreadyAnswered = false;
            bool? lastCorrect;

            if (meSnapshot.hasData && meSnapshot.data!.data() != null) {
              final data = meSnapshot.data!.data() as Map<String, dynamic>;
              alreadyAnswered = data['answeredCurrentQuestion'] ?? false;
              lastCorrect = data['lastAnswerCorrect'];
            }

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _syncTimerForQuestion(
                status: liveRoom.status,
                questionIndex: index,
                timeLimit: question.timeLimit,
                alreadyAnswered: alreadyAnswered,
              );
            });

            final canAnswer = !alreadyAnswered && !_timeUp && !_isSubmitting;
            final progress = question.timeLimit > 0
                ? (_remainingSeconds / question.timeLimit).clamp(0.0, 1.0)
                : 0.0;

            return Scaffold(
              appBar: AppBar(
                title: Text('Cau ${index + 1}/${kQuestion.length}'),
                centerTitle: true,
              ),
              body: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          question.text,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      _timeUp
                          ? 'Het gio'
                          : 'Con lai: $_remainingSeconds giay',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _timeUp ? Colors.red : Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 16),

                    Expanded(
                      child: ListView.builder(
                        itemCount: question.options.length,
                        itemBuilder: (context, i) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: ElevatedButton(
                              onPressed: canAnswer
                                  ? () async {
                                      await _submitAnswer(
                                        roomId: liveRoom.id,
                                        playerId: me.id,
                                        question: question,
                                        selectedIndex: i,
                                        remainingSeconds: _remainingSeconds,
                                      );
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: Text(
                                question.options[i],
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    if (alreadyAnswered)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (lastCorrect == true ? Colors.green : Colors.orange)
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          lastCorrect == true
                              ? 'Ban da tra loi dung. Cho host chuyen man hinh...'
                              : 'Ban da tra loi. Cho host chuyen man hinh...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: lastCorrect == true ? Colors.green : Colors.orange,
                          ),
                        ),
                      ),

                    if (_timeUp && !alreadyAnswered)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Ban da het thoi gian cho cau nay',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}