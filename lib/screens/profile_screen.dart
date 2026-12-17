import 'package:flutter/material.dart';

import '../services/local_storage.dart';
import '../services/secure_session.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Профиль'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),

            const Center(
              child: CircleAvatar(
                radius: 55,
                child: Icon(Icons.person, size: 60),
              ),
            ),

            const SizedBox(height: 20),

            ValueListenableBuilder<String>(
              valueListenable: LocalStorage.userName,
              builder: (context, name, child) {
                return Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),

            const SizedBox(height: 8),

            ValueListenableBuilder<String?>(
              valueListenable: SecureSession.email,
              builder: (context, email, child) {
                return Text(
                  email ?? 'Гостевой аккаунт',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                );
              },
            ),

            const SizedBox(height: 32),

            Card(
              child: Column(
                children: [
                  ValueListenableBuilder<String>(
                    valueListenable: LocalStorage.userName,
                    builder: (context, name, child) {
                      return ListTile(
                        leading: const Icon(Icons.person),
                        title: const Text('Имя'),
                        subtitle: Text(name),
                      );
                    },
                  ),

                  const Divider(height: 1),

                  ValueListenableBuilder<String?>(
                    valueListenable: SecureSession.email,
                    builder: (context, email, child) {
                      return ListTile(
                        leading: const Icon(Icons.email),
                        title: const Text('Email'),
                        subtitle: Text(email ?? 'Не указан'),
                      );
                    },
                  ),

                  const Divider(height: 1),

                  ValueListenableBuilder<String?>(
                    valueListenable: SecureSession.email,
                    builder: (context, email, child) {
                      return ListTile(
                        leading: const Icon(Icons.verified_user_outlined),
                        title: const Text('Статус'),
                        subtitle: Text(
                          email == null ? 'Гость' : 'Зарегистрирован',
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
