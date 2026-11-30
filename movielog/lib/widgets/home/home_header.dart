import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'MovieLog',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.violet,
          ),
        ),
        IconButton(
          onPressed: () => context.push('/search'),
          tooltip: '영화 검색',
          icon: const Icon(Icons.search, size: 32, color: AppColors.violet),
        ),
      ],
    );
  }
}
