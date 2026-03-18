import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import 'host_lobby_screen.dart';

class CreateRoomScreen  extends StatelessWidget{
  const CreateRoomScreen({super.key});

  @override
  Widget build(BuildContext context){
    final provider = context.watch<GameProvider>();
    final room = provider.currentRoom;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    if (room == null){
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy phòng')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Phòng của bạn'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 24 : 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.meeting_room,
                size: isMobile ? 60 : 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),

              Text(
                'Mã PIN phòng',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              //PIN display card
              Card(
                elevation: 8,
                child: Padding(
                  padding: EdgeInsets.all(isMobile ? 32 : 48),
                  child: SelectableText(
                    room.pin,
                    style:TextStyle(
                      fontSize: isMobile ? 48 : 72,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 8,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              
              //Copy Pin button
              OutlinedButton.icon(
                onPressed: () => _copyPin(context,room.pin),
                icon: const Icon(Icons.copy),
                label: const Text('Sao chép mã PIN'),
              ),
              
              const SizedBox(height: 48),

              //Instructions
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hướng dẫn: ',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('1. Chia sẽ mã PIN với người chơi'),
                    const SizedBox(height: 8),
                    const Text('2. Đợi người chơi tham gia'),
                    const SizedBox(height: 8),
                    const Text('3. Nhấn "Tiếp tục" để vào phòng chờ'),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              //Continue Button
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: ElevatedButton(
                  onPressed: () => _continueToLobby(context),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Tiếp tục',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      )
    );
  }
  void _copyPin(BuildContext context, String pin){
    Clipboard.setData(ClipboardData(text: pin));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã sao chép mã PIN'),
        duration: Duration(seconds: 2),
      ),
    );
  }
  void _continueToLobby(BuildContext context){
    Navigator.pushReplacement(
      context, MaterialPageRoute(
        builder: (_) => const HostLobbyScreen(),
      ),
    );
  }
}