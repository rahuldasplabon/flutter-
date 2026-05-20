import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;

  List tasks = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  Future<void> fetchTasks() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    final data = await supabase
        .from('tasks')
        .select()
        .eq('user_id', user.id)
        .order('id', ascending: false);

    if (!mounted) return;

    setState(() {
      tasks = data;
      loading = false;
    });
  }

  Future<void> addTask(String title) async {
    final user = supabase.auth.currentUser;

    if (user == null || title.trim().isEmpty) return;

    await supabase.from('tasks').insert({
      'title': title.trim(),
      'user_id': user.id,
    });

    fetchTasks();
  }

  Future<void> deleteTask(int id) async {
    await supabase.from('tasks').delete().eq('id', id);

    fetchTasks();
  }

  void showAddDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text("Add Task"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: "Enter task",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await addTask(controller.text);

              if (!mounted) return;

              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,

      body: Center(
        child: Container(
          width: 360,
          height: 720,

          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: Colors.black,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                spreadRadius: 3,
              ),
            ],
          ),

          child: ClipRRect(
            borderRadius: BorderRadius.circular(36),

            child: Scaffold(
              backgroundColor: Colors.white,

              appBar: AppBar(
                backgroundColor: Colors.blue,
                title: const Text(
                  "Task Manager",
                  style: TextStyle(color: Colors.white),
                ),
                centerTitle: true,
              ),

              body: loading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : tasks.isEmpty
                      ? const Center(
                          child: Text(
                            "No Tasks Yet",
                            style: TextStyle(fontSize: 18),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];

                            return Card(
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              margin: const EdgeInsets.only(bottom: 12),

                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue,
                                  child: Text(
                                    "${index + 1}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),

                                title: Text(
                                  task['title'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),

                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    await deleteTask(task['id']);
                                  },
                                ),
                              ),
                            );
                          },
                        ),

              floatingActionButton: FloatingActionButton(
                backgroundColor: Colors.blue,
                onPressed: showAddDialog,
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}