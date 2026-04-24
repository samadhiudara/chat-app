import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app.dart';
import '../blocs/chats/chat_bloc.dart';
import '../blocs/chats/chat_state.dart';
import 'chat_page.dart';
import 'status_viewer_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _ChatsTab(),
      const _StatusTab(),
      const _ProfileTab(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'Status'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class _StatusTab extends StatelessWidget {
  const _StatusTab();

  @override
  Widget build(BuildContext context) {
    final now = TimeOfDay.now().format(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Status'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          ListTile(
            leading: Stack(
              children: [
                const CircleAvatar(child: Text('U')),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(2),
                    child: const Icon(Icons.add, size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
            title: const Text('My status'),
            subtitle: const Text('Tap to add status update'),
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Recent updates', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              child: const Text('FR'),
            ),
            title: const Text('Friends'),
            subtitle: Text('Today, $now'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const StatusViewerPage(
                    contactName: 'Friends',
                    timeText: 'Today',
                    caption: "Weekend plan at the cafe ☕",
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              child: const Text('FA'),
            ),
            title: const Text('Family'),
            subtitle: const Text('Today, 10:30 AM'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const StatusViewerPage(
                    contactName: 'Family',
                    timeText: 'Today, 10:30 AM',
                    caption: 'Dinner ready at 8 PM 🍽️',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ChatsTab extends StatelessWidget {
  const _ChatsTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ConversePro'),
      ),
      body: BlocBuilder<ChatBloc, ChatState>(
        builder: (context, state) {
          final lastMessage = state.messages.isNotEmpty ? state.messages.last : null;
          final botSubtitle = lastMessage?.text.isNotEmpty == true
              ? lastMessage!.text
              : (lastMessage?.imagePath != null ? 'Photo' : 'Say hi to ConverseBot');
          final botTime = lastMessage?.timestamp;

          final now = DateTime.now();

          final isTyping = state.isTyping;

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(
                  'Chats',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              ListTile(
                leading: const CircleAvatar(child: Text('FR')),
                title: const Text('Friends'),
                subtitle: const Text(
                  "Let's meet this weekend at the cafe.",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 5))).format(context),
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '3',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<ChatBloc>(),
                        child: const ChatPage(currentUserId: 'user_1'),
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const CircleAvatar(child: Text('FA')),
                title: const Text('Family'),
                subtitle: const Text(
                  "Dinner is at 8 PM, don't be late!",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      TimeOfDay.fromDateTime(now.subtract(const Duration(hours: 1))).format(context),
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '1',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<ChatBloc>(),
                        child: const ChatPage(currentUserId: 'user_1'),
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const CircleAvatar(child: Text('WK')),
                title: const Text('Work Group'),
                subtitle: const Text(
                  "Please review the latest design before standup.",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  TimeOfDay.fromDateTime(now.subtract(const Duration(hours: 3))).format(context),
                  style: const TextStyle(fontSize: 12),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<ChatBloc>(),
                        child: const ChatPage(currentUserId: 'user_1'),
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 0),
              ListTile(
                leading: const CircleAvatar(child: Text('CB')),
                title: const Text('ConverseBot'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isTyping ? 'Typing…' : botSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isTyping ? 'Online' : 'Last seen today',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                trailing: botTime != null
                    ? Text(
                        TimeOfDay.fromDateTime(botTime.toLocal()).format(context),
                        style: const TextStyle(fontSize: 12),
                      )
                    : null,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<ChatBloc>(),
                        child: const ChatPage(currentUserId: 'user_1'),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 24),
          Center(
            child: CircleAvatar(
              radius: 40,
              child: Text(
                'U',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Demo User',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              '+91 00000 00000',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          SwitchListTile(
            value: ThemeController.themeMode.value == ThemeMode.dark,
            title: const Text('Dark mode'),
            secondary: const Icon(Icons.dark_mode_outlined),
            onChanged: (_) {
              ThemeController.toggle();
            },
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('Privacy'),
            subtitle: Text('Security notifications, blocked contacts'),
          ),
          const ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('Notifications'),
            subtitle: Text('Message, group & call tones'),
          ),
        ],
      ),
    );
  }
}
