import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/console_provider.dart';

class ConsoleScreen extends StatefulWidget {
  const ConsoleScreen({Key? key}) : super(key: key);

  @override
  State<ConsoleScreen> createState() => _ConsoleScreenState();
}

class _ConsoleScreenState extends State<ConsoleScreen> {
  final TextEditingController _commandController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ConsoleProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Console'),
        actions: [
          IconButton(
            icon: Icon(provider.isConnected ? Icons.link_off : Icons.link),
            tooltip: provider.isConnected ? 'Déconnecter' : 'Connecter',
            onPressed: () {
              if (provider.isConnected) {
                provider.disconnect();
              } else {
                provider.connectToServer();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => provider.clearHistory(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.black87,
              child: ListView.builder(
                controller: _scrollController,
                itemCount: provider.history.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: Text(
                    provider.history[index],
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.greenAccent,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Container(
            color: const Color(0xFF1E1E2C),
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commandController,
                    style: const TextStyle(fontFamily: 'monospace', color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Entrez une commande...',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.chevron_right, color: Colors.greenAccent),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.greenAccent),
                  onPressed: () {
                    final cmd = _commandController.text.trim();
                    if (cmd.isNotEmpty) {
                      provider.sendCommand(cmd);
                      _commandController.clear();
                      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _commandController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}