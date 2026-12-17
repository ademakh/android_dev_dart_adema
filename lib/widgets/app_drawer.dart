import 'package:flutter/material.dart';

import '../services/local_storage.dart';
import '../screens/profile_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ValueListenableBuilder<String>(
              valueListenable: LocalStorage.userName,
              builder: (context, name, child) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,

                  leading: const CircleAvatar(
                    radius: 26,
                    child: Icon(Icons.person),
                  ),

                  title: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  trailing: const Icon(Icons.chevron_right),

                  onTap: () {
                    final navigator = Navigator.of(context);

                    navigator.pop();

                    navigator.push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                );
              },
            ),

            const Divider(height: 32),

            ValueListenableBuilder<bool>(
              valueListenable: LocalStorage.isDark,
              builder: (context, isDark, child) {
                return SwitchListTile(
                  contentPadding: EdgeInsets.zero,

                  title: const Text('Тёмный режим'),

                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),

                  value: isDark,

                  onChanged: (value) {
                    LocalStorage.setDarkMode(value);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
