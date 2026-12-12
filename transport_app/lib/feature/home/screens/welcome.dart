import 'package:flutter/material.dart';
import 'package:cam_ride/core/constants/app_colors.dart';
import 'package:cam_ride/feature/auth/screens/login.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() {
    return WelcomeState();
  }
}

class WelcomeState extends State<WelcomePage> {
  // ភាសាលំនាំដើម
  String selectedLanguage = 'km';

  // ប្តូរភាសា
  void selectLanguage(String language) {
    setState(() {
      selectedLanguage = language;
    });
  }

  // ប៊ូតុងបន្ត
  void onContinue() {
    debugPrint('Selected language: $selectedLanguage');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  // កាតជ្រើសរើសភាសា (ប្រើម្តងទៀតបានសម្រាប់ភាសាណាក៏បាន)
  Widget _languageCard({
    required String code,
    required String flag,
    required String title,
    required String subtitle,
  }) {
    final isSelected = selectedLanguage == code;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => selectLanguage(code),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardLen,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? AppColors.secondaryColor
                  : AppColors.borderCard,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 32)),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.heading3.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTextStyles.label.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              // បង្ហាញសញ្ញាធីក
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.primaryColor,
                  size: 28,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.peddingY,
            vertical: AppSizes.peddingX,
          ),
          child: Column(
            children: [
              const SizedBox(height: 50),

              // ឡូហ្គោកម្មវិធី
              Image.asset(
                'assets/icon/logoApp.png',
                width: 130,
                height: 130,
              ),

              const SizedBox(height: 16),

              // ចំណងជើងស្វាគមន៍
              Text(
                'សូមស្វាគមន៍មកកាន់ CamRide',
                textAlign: TextAlign.center,
                style: AppTextStyles.heading2.copyWith(
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 12),

              // ចំណងជើងរង
              Text(
                'សូមជ្រើសរើសភាសាដែលអ្នកចូលចិត្ត',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),

              const Spacer(),

              // ភាសាខ្មែរ
              _languageCard(
                code: 'km',
                flag: '🇰🇭',
                title: 'ភាសាខ្មែរ',
                subtitle: 'Khmer',
              ),

              const SizedBox(height: 16),

              // ភាសាអង់គ្លេស
              _languageCard(
                code: 'en',
                flag: '🇬🇧',
                title: 'English',
                subtitle: 'ភាសាអង់គ្លេស',
              ),

              const Spacer(),

              // ប៊ូតុងបន្ត
              SizedBox(
                width: double.infinity,
                height: 68,
                child: ElevatedButton(
                  onPressed: onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('បន្ត', style: AppTextStyles.button),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 24),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}