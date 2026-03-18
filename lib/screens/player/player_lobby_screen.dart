import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/player.dart';
import '../../models/room.dart';
import '../../providers/game_provider.dart';
import '../../services/player_service.dart';
import '../../services/room_service.dart';
import 'quiz_screen.dart';

class PlayerLobbyScreen extends StatefulWidget {
  const PlayerLobbyScreen({super.key});

  @override
  State<PlayerLobbyScreen> createState() => _PlayerLobbyScreenState();
}

class _PlayerLobbyScreenState extends State<PlayerLobbyScreen> {
  bool _navigatedToQuiz = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final room = provider.currentRoom;
    final player = provider.currentPlayer;

    if (room == null || player == null) {
      return const Scaffold(
        body: Center(child: Text('Khong tim thay du lieu phong')),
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

        if (roomSnapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Loi ket noi phong: ${roomSnapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final liveRoom = roomSnapshot.data!;

        if (liveRoom.status == RoomStatus.showingQuestion && !_navigatedToQuiz) {
          _navigatedToQuiz = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const QuizScreen()),
            );
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Phong cho - PIN ${liveRoom.pin}'),
            centerTitle: true,
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.primaryContainer,
                child: const Text(
                  'Dang doi host bat dau...',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Player>>(
                  stream: PlayerService().watchPlayers(liveRoom.id),
                  builder: (context, playerSnapshot) {
                    if (playerSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (playerSnapshot.hasError) {
                      return Center(
                        child: Text(
                          'Loi tai danh sach nguoi choi: ${playerSnapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    final players = playerSnapshot.data ?? [];
                    if (players.isEmpty) {
                      return const Center(child: Text('Chua co nguoi choi trong phong'));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: players.length,
                      itemBuilder: (context, index) {
                        final p = players[index];
                        final isMe = p.id == player.id;

                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
                              ),
                            ),
                            title: Text(
                              isMe ? '${p.name} (Ban)' : p.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text('Diem: ${p.score}'),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}