import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../sync/presentation/widgets/sync_card.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  static const double _maxContentWidth = 560;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final user = auth.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingMd,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (user != null)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.account_circle_outlined),
                      title: Text(
                        user.name,
                        style: context.textTheme.titleMedium,
                      ),
                      subtitle: Text(user.email),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                const SyncCard(),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: auth.isLoading
                      ? null
                      : ref.read(authNotifierProvider.notifier).logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
