import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../services/player_service.dart';
import '../../models/player.dart';
import 'host_control_screen.dart';

class HostLobbyScreen extends StatelessWidget {
  const HostLobbyScreen({super.key});

  @override
  Widget build(BuildContext context){
    final provider = context.watch<GameProvider>();
    final room = provider.currentRoom;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    if (room == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy phòng')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('Phòng chờ - PIN: ${room.pin}'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Column(
              children: [
                Icon(
                  Icons.people,
                  size: isMobile ? 40 : 60,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  'Đang chờ người chơi tham gia...',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Players List
          Expanded(
            child: StreamBuilder<List<Player>>(
              stream: PlayerService().watchPlayers(room.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Loi ket noi: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                final players = snapshot.data ?? [];

                if (players.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_search,
                          size: isMobile ? 64 : 80,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Chưa có người chơi nào',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  itemCount: players.length,
                  itemBuilder: (context, index) {
                    final player = players[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Text(
                            player.name.isEmpty ? '?' : player.name[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          player.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: isMobile ? 24 : 28,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Start Button
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: StreamBuilder<List<Player>>(
              stream: PlayerService().watchPlayers(room.id),
              builder: (context, snapshot) {
                final players = snapshot.data ?? [];
                final canStart = players.isNotEmpty;

                return ElevatedButton(
                  onPressed: canStart ? () => _startGame(context) : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    disabledBackgroundColor: Colors.grey[300],
                  ),
                  child: Text(
                    canStart
                        ? 'Bắt đầu (${players.length} người chơi)'
                        : 'Đang chờ người chơi...',
                    style: const TextStyle(fontSize: 18),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _startGame(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HostControlScreen(),
      ),
    );
  }
}