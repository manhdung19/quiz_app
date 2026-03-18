import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'host/create_room_screen.dart';
import 'player/join_room_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showContent = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _showContent = true);
    });
  }

  @override
  Widget build(BuildContext context){
    final provider = context.watch<GameProvider>();
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondaryContainer,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isMobile ? 24 : 48),
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOut,
                    offset: _showContent ? Offset.zero : const Offset(0, 0.08),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 450),
                      opacity: _showContent ? 1 : 0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.quiz,
                            size: isMobile ? 80 : 120,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Quiz App',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: isMobile ? 32 : 48,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Live Interactive Quiz',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 64),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: provider.isLoading ? null : () => _createRoom(context),
                                  icon: const Icon(Icons.add_circle_outline, size: 28),
                                  label: const Text(
                                    'Tạo phòng (Host)',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 20),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  onPressed: provider.isLoading ? null : () => _joinRoom(context),
                                  icon: const Icon(Icons.login, size: 28),
                                  label: const Text(
                                    'Tham gia phòng',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 20),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (provider.isLoading)
                Container(
                  color: Colors.black26,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
    );
  }
  void _createRoom(BuildContext context) async {
    final provider = context.read<GameProvider>();
    await provider.createRoom();

    if (context.mounted && provider.currentRoom != null){
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CreateRoomScreen(),
          ),
      );
    } else if (context.mounted && provider.error != null){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error!)),
      );
    }
  }


void _joinRoom(BuildContext context){
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const JoinRoomScreen(),
    ),
  );
}
}