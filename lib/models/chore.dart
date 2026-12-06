class Chore {
  final String id;
  final String title;
  final String assignedKidId;
  bool isDone;
  final int value;

  Chore({
    required this.id, 
    required this.title, 
    required this.assignedKidId, 
    this.isDone = false,
    this.value = 1
  });
}
