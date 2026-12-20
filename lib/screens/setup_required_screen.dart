import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// تظهر عندما لا تكون مفاتيح Supabase مضبوطة بعد.
class SetupRequiredScreen extends StatelessWidget {
  const SetupRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            const SizedBox(height: 24),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Image.asset(
                  'assets/logo.png',
                  width: 110,
                  height: 110,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'إعداد قاعدة البيانات مطلوب',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.pureWhite,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'لتشغيل التطبيق يجب ربطه بمشروع Supabase أولاً. اتبع الخطوات:',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 13,
                height: 1.8,
                color: AppColors.metallicSilver,
              ),
            ),
            const SizedBox(height: 22),
            const _Step(
              index: '1',
              title: 'أنشئ مشروعاً على Supabase',
              body: 'افتح supabase.com وأنشئ مشروعاً جديداً.',
            ),
            const _Step(
              index: '2',
              title: 'نفّذ ملف قاعدة البيانات',
              body:
                  'من محرّر SQL نفّذ محتوى الملف: supabase/schema.sql ثم supabase/seed.sql',
            ),
            const _Step(
              index: '3',
              title: 'شغّل التطبيق بالمفاتيح',
              body:
                  'flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co '
                  '--dart-define=SUPABASE_ANON_KEY=eyJhbGci...',
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1E2C55)),
              ),
              child: const Text(
                'ملاحظة: يمكنك أيضاً تعديل القيم الافتراضية في الملف\n'
                'lib/config/supabase_config.dart',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12,
                  height: 1.8,
                  color: AppColors.electricBlueLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String index;
  final String title;
  final String body;

  const _Step({
    required this.index,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E2C55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              gradient: AppColors.blueGradient,
              shape: BoxShape.circle,
            ),
            child: Text(
              index,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.pureWhite,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 12,
                    height: 1.7,
                    color: AppColors.metallicSilver,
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
