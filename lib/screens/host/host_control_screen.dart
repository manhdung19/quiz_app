import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/question.dart';
import '../../models/player.dart';
import '../../models/room.dart';
import '../../providers/game_provider.dart';
import '../leaderboard_screen.dart';
import '../../services/player_service.dart';
import '../../services/room_service.dart';


class HostControlScreen extends StatefulWidget {
  const HostControlScreen({super.key});

  @override
  State<HostControlScreen> createState() => _HostControlScreenState();
}

class _HostControlScreenState extends State<HostControlScreen> {
  final _roomService = RoomService();
  final _playerService = PlayerService();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final room = provider.currentRoom;

    if (room == null) {
      return const Scaffold(
        body: Center(child: Text('Khong tim thay phong')),
      );
    }

    return StreamBuilder<Room>(
      stream: _roomService.watchRoom(room.id),
      builder: (context, roomSnapshot) {
        if (!roomSnapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final liveRoom = roomSnapshot.data!;
        final questionIndex = liveRoom.currentQuestionIndex;
        final hasQuestion = questionIndex >= 0 && questionIndex < kQuestion.length;
        final currentQuestion = hasQuestion ? kQuestion[questionIndex] : null;

        return Scaffold(
          appBar: AppBar(
            title: Text('Host Control - PIN ${liveRoom.pin}'),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStatusCard(context, liveRoom),
                const SizedBox(height: 16),

                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: _buildQuestionArea(
                        context,
                        liveRoom,
                        currentQuestion?.text,
                        currentQuestion?.options,
                        questionIndex,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                StreamBuilder<List<Player>>(
                  stream: _playerService.watchPlayers(liveRoom.id),
                  builder: (context, playerSnapshot) {
                    final players = playerSnapshot.data ?? [];
                    final answeredCount = players.where((p) => p.answeredCurrentQuestion).length;
                    return _buildBottomActions(
                      context,
                      liveRoom,
                      players.length,
                      answeredCount,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusCard(BuildContext context, Room room) {
    String label;
    Color color;

    switch (room.status) {
      case RoomStatus.waiting:
        label = 'Dang cho host bat dau';
        color = Colors.orange;
        break;
      case RoomStatus.showingQuestion:
        label = 'Dang hien thi cau hoi';
        color = Colors.blue;
        break;
      case RoomStatus.showingLeaderboard:
        label = 'Dang hien thi bang xep hang';
        color = Colors.purple;
        break;
      case RoomStatus.finished:
        label = 'Game da ket thuc';
        color = Colors.green;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.w700, color: color),
      ),
    );
  }

  Widget _buildQuestionArea(
    BuildContext context,
    Room room,
    String? questionText,
    List<String>? options,
    int questionIndex,
  ) {
    if (room.status == RoomStatus.waiting) {
      return const Center(
        child: Text(
          'Nhan Bat dau de hien thi cau hoi dau tien',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    if (room.status == RoomStatus.finished) {
      return const Center(
        child: Text(
          'Hoan tat bo cau hoi',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      );
    }

    if (room.status == RoomStatus.showingLeaderboard) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Bang xep hang hien tai',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LeaderboardScreen(roomId: room.id, compact: true),
          ),
        ],
      );
    }

    if (questionText == null || options == null) {
      return const Center(
        child: Text('Khong tim thay du lieu cau hoi'),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cau ${questionIndex + 1} / ${kQuestion.length}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text(
            questionText,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < options.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('${i + 1}. ${options[i]}'),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    Room room,
    int playerCount,
    int answeredCount,
  ) {
    String infoText = 'Nguoi choi: $playerCount | Da tra loi: $answeredCount';

    if (room.status == RoomStatus.finished) {
      return Column(
        children: [
          Text(infoText),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text('Ve man hinh chinh'),
          ),
        ],
      );
    }

    VoidCallback? primaryAction;
    String primaryLabel;

    if (room.status == RoomStatus.waiting) {
      primaryLabel = 'Bat dau';
      primaryAction = () async {
        await _roomService.startGame(room.id);
      };
    } else if (room.status == RoomStatus.showingQuestion) {
      primaryLabel = 'Hien leaderboard';
      primaryAction = () async {
        await _roomService.showLeaderboard(room.id);
      };
    } else {
      final nextIndex = room.currentQuestionIndex + 1;
      final hasMore = nextIndex < kQuestion.length;
      primaryLabel = hasMore ? 'Cau tiep theo' : 'Ket thuc game';
      primaryAction = () async {
        if (hasMore) {
          await _roomService.nextQuestion(room.id, nextIndex);
        } else {
          await _roomService.finishGame(room.id);
        }
      };
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          infoText,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: primaryAction,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(primaryLabel),
        ),
      ],
    );
  }
}
