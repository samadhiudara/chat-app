import 'package:flutter/material.dart';

class ChatInfoPage extends StatelessWidget {
  const ChatInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat info'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 24),
          Center(
            child: CircleAvatar(
              radius: 40,
              child: Text(
                'CB',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'ConverseBot',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'Online',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.photo_outlined),
            title: Text('Media, links and docs'),
            subtitle: Text('Photos and files shared in this chat'),
            trailing: Text('—'),
          ),
          const ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('Mute notifications'),
          ),
          const ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('Encryption'),
            subtitle: Text('Messages are stored only on this device'),
          ),
        ],
      ),
    );
  }
}
