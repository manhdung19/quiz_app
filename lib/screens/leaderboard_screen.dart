import 'package:flutter/material.dart';
import '../models/player.dart';
import '../services/player_service.dart';

class LeaderboardScreen extends StatelessWidget {
  final String roomId;
  final bool compact;

  const LeaderboardScreen({
    super.key,
    required this.roomId,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Player>>(
      stream: PlayerService().watchPlayers(roomId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Loi tai bang xep hang: ${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }

        final players = snapshot.data ?? [];
        if (players.isEmpty) {
          return const Center(child: Text('Chua co du lieu xep hang'));
        }

        final content = ListView.separated(
          shrinkWrap: compact,
          physics: compact ? const NeverScrollableScrollPhysics() : null,
          itemCount: players.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final p = players[index];
            final rank = index + 1;
            final medal = rank == 1
                ? '🥇'
                : rank == 2
                    ? '🥈'
                    : rank == 3
                        ? '🥉'
                        : '#$rank';

            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(medal)),
                title: Text(
                  p.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(p.lastAnswerCorrect ? 'Cau truoc: Dung' : 'Cau truoc: Sai/Chua tra loi'),
                trailing: Text(
                  '${p.score} diem',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            );
          },
        );

        if (compact) {
          return content;
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Bang xep hang'),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: content,
              ),
            ),
          ),
        );
      },
    );
  }
}