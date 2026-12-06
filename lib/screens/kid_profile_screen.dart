import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/family_provider.dart';

class KidProfileScreen extends StatelessWidget {
  final String kidId;
  const KidProfileScreen({super.key, required this.kidId});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FamilyProvider>(context);
    final kid = provider.kids.firstWhere((k) => k.id == kidId);
    final myChores = provider.chores.where((c) => c.assignedKidId == kidId).toList();

    return Scaffold(
      backgroundColor: Colors.lightBlue[50],
      appBar: AppBar(title: Text('${kid.nickname}\'s Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Big Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  Text(kid.avatar, style: const TextStyle(fontSize: 60)),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kid.nickname, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 30),
                          const SizedBox(width: 8),
                          Text('${kid.stars} Stars', style: const TextStyle(fontSize: 24, color: Colors.orange)),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Chore List
            Expanded(
              child: ListView.builder(
                itemCount: myChores.length,
                itemBuilder: (context, index) {
                  final chore = myChores[index];
                  return Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(chore.title, style: const TextStyle(fontSize: 20)),
                      leading: Icon(
                        chore.isDone ? Icons.check_circle : Icons.circle_outlined,
                        color: chore.isDone ? Colors.green : Colors.grey,
                        size: 40,
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.amber[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('+${chore.value} ⭐', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      onTap: () {
                        // Kid can toggle too (In real app, maybe parent approval needed)
                        provider.toggleChore(chore.id);
                      },
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
