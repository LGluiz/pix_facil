import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pix_facil/core/navigation/rota.dart';
import 'package:pix_facil/core/style/app_colors.dart';
import 'package:pix_facil/core/style/app_sizes.dart';
import 'package:pix_facil/core/style/app_text_styles.dart';
import 'package:pix_facil/ui/screen/home/home_screen.dart';
import 'package:pix_facil/ui/screen/onboarding/onboarding_screen.dart';
import 'package:pix_facil/ui/screen/splash/splash_view_model.dart';
import 'package:pix_facil/ui/widget/android_safe_area.dart';
import 'package:pix_facil/ui/widget/app_button.dart';

/// Tela de abertura do Pix Fácil.
class SplashScreen extends StatefulWidget with RouteName {
  const SplashScreen({super.key});

  @override
  String get rota => 'splash_screen';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SplashViewModel _viewModel = SplashViewModel();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final SplashDestination dest = await _viewModel.initialize();
    if (!mounted) return;

    if (dest == SplashDestination.home) {
      await Rota.pushReplacement(context, const HomeScreen());
    } else if (dest == SplashDestination.onboarding) {
      await Rota.pushReplacement(context, const OnboardingScreen());
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: AndroidSafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (BuildContext context, _) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.s24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        LucideIcons.qrCode,
                        size: 44,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s20),
                    Text(
                      'Pix Fácil',
                      style: AppTextStyles.titleLarge(color: scheme.onSurface)
                          .copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: AppSizes.s8),
                    Text(
                      'Cobrar nunca foi tão simples.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSizes.s32),
                    if (_viewModel.errorMessage != null) ...<Widget>[
                      Text(
                        _viewModel.errorMessage!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium(color: scheme.error),
                      ),
                      const SizedBox(height: AppSizes.s16),
                      AppButton(
                        label: 'Tentar novamente',
                        fullWidth: false,
                        onPressed: _boot,
                      ),
                    ] else
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.6,
                          color: scheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
