import 'package:flutter/material.dart';
import 'sport_category_page.dart';

class BadmintonPage extends StatelessWidget {
  const BadmintonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SportCategoryPage(sportType: 'Badminton', title: 'Badminton');
  }
}
