import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/family_provider.dart';
import 'screens/parent_dashboard.dart';

void main() {
  runApp(const ChoreChampionApp());
}

class ChoreChampionApp extends StatelessWidget {
  const ChoreChampionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FamilyProvider()),
      ],
      child: MaterialApp(
        title: 'Chore Champion',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          useMaterial3: true,
        ),
        home: const ParentDashboard(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
