import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../theme/app_text_styles.dart';
import '../view_models/about_view_model.dart';
import '../widgets/movielog_button.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  static const routePath = '/my/about';
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AboutViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('앱 정보', style: AppTextStyles.titleLarge),
        centerTitle: true,
        leading: IconButton(
          tooltip: '마이페이지로 돌아가기',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/my');
            }
          },
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(32),
          children: [
            SvgPicture.asset(
              'assets/logos/movielog_logo.svg',
              height: 100,
              width: 100,
            ),
            const SizedBox(height: 24),
            const Text(
              'MovieLog',
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: 12),
            if (vm.loading)
              const Center(child: CircularProgressIndicator())
            else if (vm.error != null) ...[
              Text(vm.error!, style: AppTextStyles.bodyMedium),
              MovieLogButton(label: '다시 시도', onPressed: vm.load),
            ] else
              Text(
                '버전 ${vm.version ?? ''}',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium,
              ),
            const SizedBox(height: 48),
            SvgPicture.asset(
              'assets/logos/tmdb.svg',
              height: 32,
              semanticsLabel: 'The Movie Database (TMDB)',
            ),
            const SizedBox(height: 20),
            const Text(
              'This product uses the TMDB API but is not endorsed or certified by TMDB.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 32),
            const Text(
              '영화 정보와 포스터는 TMDB에서 제공합니다.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'MovieLog',
                applicationVersion: vm.version,
              ),
              child: const Text('오픈소스 라이선스', style: AppTextStyles.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}
