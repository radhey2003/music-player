import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/data/user_profile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routeName = 'settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (authState.user != null)
            _ProfileHeader(
              name: authState.user!.displayName,
              email: authState.user!.email,
              avatarUrl: authState.user!.avatarUrl,
              tier: authState.user!.subscriptionTier,
            ),
          const SizedBox(height: 20),
          _SettingsSection(
            title: 'Playback',
            children: [
              SwitchListTile(
                value: true,
                onChanged: (_) {},
                title: const Text('Gapless playback'),
                subtitle: const Text('Smooth transitions between songs'),
              ),
              SwitchListTile(
                value: authState.user?.subscriptionTier == SubscriptionTier.premium,
                onChanged: authState.user?.subscriptionTier == SubscriptionTier.premium ? (_) {} : null,
                title: const Text('Download for offline'),
                subtitle: const Text('Available for Premium listeners'),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Audio quality',
            children: [
              ListTile(
                title: const Text('Streaming quality'),
                subtitle: const Text('Auto (adjusts to your connection)'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                title: const Text('Normalize volume'),
                subtitle: const Text('Keep volume consistent across tracks'),
                trailing: Switch(
                  value: true,
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Account',
            children: [
              ListTile(
                leading: const Icon(Icons.security),
                title: const Text('Security & login'),
                subtitle: const Text('Manage connected devices and sessions'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Log out'),
                onTap: () => ref.read(authControllerProvider.notifier).signOut(),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: authState.user?.subscriptionTier == SubscriptionTier.premium
                    ? null
                    : () => ref.read(authControllerProvider.notifier).upgradeToPremium(),
                child: Text(
                  authState.user?.subscriptionTier == SubscriptionTier.premium ? 'You are Premium' : 'Go Premium',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.tier,
  });

  final String name;
  final String email;
  final String avatarUrl;
  final SubscriptionTier tier;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withOpacity(0.05),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundImage: NetworkImage(avatarUrl),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  email,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: tier == SubscriptionTier.premium ? Colors.amber : Colors.white24,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    tier == SubscriptionTier.premium ? 'Premium listener' : 'Free tier',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: tier == SubscriptionTier.premium ? Colors.black : Colors.white70,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...children,
        const SizedBox(height: 24),
      ],
    );
  }
}

