import 'package:flutter/material.dart';
import 'sport_category_page.dart';

class JoggingPage extends StatelessWidget {
  const JoggingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SportCategoryPage(sportType: 'Jogging', title: 'Jogging');
  }
}
