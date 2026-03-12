
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo placeholder
            Image.asset(
              'assets/icon/app_icon.png',
              width: 200,
              height: 200,
            ),
            /*Icon(
              Icons.receipt_long,
              size: 100,
              color: Theme.of(context).primaryColor,
            ),*/
            const SizedBox(height: 24),
            Text(
              'WicklerBillCorp',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
