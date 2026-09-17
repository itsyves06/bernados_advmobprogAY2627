// Enhancement 3: Add settings page to move the dark/light mode switch
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/user_service.dart';
import '../widgets/custom_text.dart';

class SettingsScreen extends StatelessWidget {
  // This screen allows users to toggle between dark and light themes.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(
      context,
    ); // This access the ThemeProvider to get the current theme state and toggle it.

    return Scaffold(
      appBar: AppBar(
        title: CustomText(
          text: 'Settings',
          fontSize: 20.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          SwitchListTile(
            title: CustomText(
              text: 'Dark Mode',
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
            ),
            subtitle: CustomText(
              text: 'Switch between light and dark themes',
              fontSize: 12.sp,
            ),
            value: themeProvider
                .isDark, // This gets the current theme state from the ThemeProvider.
            onChanged: (value) {
              // This is called when the user toggles the switch.
              themeProvider
                  .toggleTheme(); // This toggles the theme when the switch is changed.
            },
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]
                    : const Color.fromARGB(255, 63, 63, 62),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              onPressed: () async {
                await UserService().logout();

                if (!context.mounted) return;

                Navigator.pushReplacementNamed(context, '/signin');
              },
              icon: const Icon(Icons.logout),
              label: const Text('Log Out'),
            ),
          ),
        ],
      ),
    );
  }
}
