import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/family_provider.dart';
import 'kid_profile_screen.dart';

class ParentDashboard extends StatelessWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FamilyProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chore Champion 🏆'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showSettingsDialog(context, provider),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Column(
        children: [
          // Kids List
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(16),
              itemCount: provider.kids.length,
              itemBuilder: (context, index) {
                final kid = provider.kids[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => KidProfileScreen(kidId: kid.id)));
                  },
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 16),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.blue[100],
                          child: Text(kid.avatar, style: const TextStyle(fontSize: 28)),
                        ),
                        const SizedBox(height: 8),
                        Text(kid.nickname, overflow: TextOverflow.ellipsis),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.star, size: 12, color: Colors.amber),
                            Text('${kid.stars}'),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('All Chores', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.chores.length,
              itemBuilder: (context, index) {
                final chore = provider.chores[index];
                final kid = provider.kids.firstWhere((k) => k.id == chore.assignedKidId);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: Colors.transparent, child: Text(kid.avatar)),
                    title: Text(chore.title),
                    subtitle: Text('Assignee: ${kid.nickname} • ${chore.value} Stars'),
                    trailing: Checkbox(
                      value: chore.isDone,
                      activeColor: Colors.green,
                      onChanged: (val) {
                        provider.toggleChore(chore.id);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddChoreDialog(context, provider);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddChoreDialog(BuildContext context, FamilyProvider provider) {
    final titleController = TextEditingController();
    String? selectedKidId = provider.kids.isNotEmpty ? provider.kids.first.id : null;
    int starValue = 5;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add New Chore'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Chore Title',
                  hintText: 'e.g., Clean Room',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedKidId,
                decoration: const InputDecoration(labelText: 'Assign to'),
                items: provider.kids.map((kid) {
                  return DropdownMenuItem(
                    value: kid.id,
                    child: Row(
                      children: [
                        Text(kid.avatar, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text(kid.nickname),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => selectedKidId = value);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Star Value: '),
                  Expanded(
                    child: Slider(
                      value: starValue.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: '$starValue ⭐',
                      onChanged: (value) {
                        setState(() => starValue = value.toInt());
                      },
                    ),
                  ),
                  Text('$starValue'),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty && selectedKidId != null) {
                  provider.addChore(
                    titleController.text,
                    selectedKidId!,
                    starValue,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context, FamilyProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.settings, color: Colors.indigo),
            SizedBox(width: 8),
            Text('Settings'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.person_add, color: Colors.blue),
                title: const Text('Add Kid'),
                subtitle: const Text('Add a new child profile'),
                onTap: () {
                  Navigator.pop(context);
                  _showAddKidDialog(context, provider);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.cleaning_services, color: Colors.green),
                title: const Text('Clear Completed Chores'),
                subtitle: const Text('Remove all done chores'),
                onTap: () {
                  Navigator.pop(context);
                  _showConfirmDialog(
                    context,
                    'Clear Completed Chores?',
                    'This will remove all completed chores from the list.',
                    () => provider.clearCompletedChores(),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.star_border, color: Colors.amber),
                title: const Text('Reset All Stars'),
                subtitle: const Text('Reset star counts to zero'),
                onTap: () {
                  Navigator.pop(context);
                  _showConfirmDialog(
                    context,
                    'Reset All Stars?',
                    'This will set all kids\' star counts back to zero.',
                    () => provider.resetAllStars(),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.delete_sweep, color: Colors.red),
                title: const Text('Reset All Data'),
                subtitle: const Text('Clear all chores and reset stars'),
                onTap: () {
                  Navigator.pop(context);
                  _showConfirmDialog(
                    context,
                    'Reset All Data?',
                    'This will delete all chores and reset all star counts. This cannot be undone!',
                    () => provider.resetAllData(),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.info_outline, color: Colors.grey),
                title: const Text('About'),
                subtitle: const Text('Chore Champion v1.0.0'),
                onTap: () {
                  Navigator.pop(context);
                  _showAboutDialog(context);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAddKidDialog(BuildContext context, FamilyProvider provider) {
    final nameController = TextEditingController();
    String selectedEmoji = '👦';
    final emojis = ['👦', '👧', '🧒', '👶', '🦁', '🐱', '🐶', '🐻', '🐼', '🦊', '🐰', '🐯'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add New Kid'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nickname',
                  hintText: 'e.g., Alex',
                ),
              ),
              const SizedBox(height: 16),
              const Text('Choose Avatar:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: emojis.map((emoji) {
                  final isSelected = emoji == selectedEmoji;
                  return GestureDetector(
                    onTap: () => setState(() => selectedEmoji = emoji),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.indigo.withOpacity(0.2) : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.indigo : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 28)),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  provider.addKid(nameController.text, selectedEmoji);
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmDialog(BuildContext context, String title, String message, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              onConfirm();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Chore Champion'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🏆 Chore Champion', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Version 1.0.0'),
            SizedBox(height: 16),
            Text('A family chore tracking app that makes household tasks fun and rewarding!'),
            SizedBox(height: 16),
            Text('Features:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('• Track chores for multiple kids'),
            Text('• Earn stars for completed tasks'),
            Text('• Motivate children with rewards'),
            Text('• Simple and easy to use'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
