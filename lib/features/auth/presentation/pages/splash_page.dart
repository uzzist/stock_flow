import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../widgets/auth_header.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AuthHeader(),
              SizedBox(height: AppSpacing.xl),
              CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
