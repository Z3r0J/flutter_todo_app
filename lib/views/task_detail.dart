import 'package:flutter/material.dart';
import 'package:flutter_todo_app/data/model/task.dart';
import 'package:flutter_todo_app/controller/task_controller.dart';
import 'package:flutter_todo_app/views/edit_task.dart';
import 'package:provider/provider.dart';

class TaskDetailView extends StatefulWidget {
  final int taskId;

  const TaskDetailView({super.key, required this.taskId});

  @override
  State<TaskDetailView> createState() => _TaskDetailViewState();
}

class _TaskDetailViewState extends State<TaskDetailView> {
  @override
  Widget build(BuildContext context) {
    final taskController = Provider.of<TaskController>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final task = await taskController.getTaskById(widget.taskId);
              if (task != null && context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditTaskScreen(
                      task: task,
                      taskController: taskController,
                    ),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Task'),
                  content: const Text(
                    'Are you sure you want to delete this task?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );

              if (confirmed == true && context.mounted) {
                await taskController.deleteTask(widget.taskId);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<Task?>(
        future: taskController.getTaskById(widget.taskId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          final task = snapshot.data;
          if (task == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Task not found'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: task.completed
                      ? (isDark ? Colors.green.shade900 : Colors.green.shade50)
                      : (isDark
                            ? Colors.orange.shade900
                            : Colors.orange.shade50),
                  child: Row(
                    children: [
                      Icon(
                        task.completed
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: task.completed ? Colors.green : Colors.orange,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        task.completed ? 'Completed' : 'Pending',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: task.completed
                              ? (isDark
                                    ? Colors.green.shade300
                                    : Colors.green.shade700)
                              : (isDark
                                    ? Colors.orange.shade300
                                    : Colors.orange.shade700),
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await taskController.toggleTaskCompletion(task);
                          setState(() {}); // Force rebuild
                        },
                        icon: Icon(task.completed ? Icons.undo : Icons.check),
                        label: Text(
                          task.completed ? 'Mark Pending' : 'Mark Complete',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: task.completed
                              ? Colors.orange
                              : Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // Task Information
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Task ID
                      _buildInfoSection(
                        context,
                        icon: Icons.tag,
                        label: 'Task ID',
                        content: '#${task.id}',
                      ),
                      const Divider(height: 32),

                      // Title
                      _buildInfoSection(
                        context,
                        icon: Icons.title,
                        label: 'Title',
                        content: task.title,
                      ),
                      const Divider(height: 32),

                      // Description
                      _buildInfoSection(
                        context,
                        icon: Icons.description,
                        label: 'Description',
                        content: task.description.isNotEmpty
                            ? task.description
                            : 'No description provided',
                        isDescription: task.description.isEmpty,
                      ),
                      const Divider(height: 32),

                      // Status
                      _buildInfoSection(
                        context,
                        icon: Icons.info_outline,
                        label: 'Status',
                        content: task.completed ? 'Completed ✓' : 'Pending',
                        statusColor: task.completed
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoSection(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String content,
    bool isDescription = false,
    Color? statusColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isDescription ? FontWeight.normal : FontWeight.w500,
            color: isDescription
                ? colorScheme.onSurfaceVariant.withOpacity(0.6)
                : statusColor ?? colorScheme.onSurface,
            fontStyle: isDescription ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ],
    );
  }
}
