import 'dart:math';
import 'dart:ui';

import 'package:basic_notes_using_offline_storage/models/notes.dart';
import 'package:basic_notes_using_offline_storage/services/database_helper.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final DatabaseHelper db = DatabaseHelper();
  List<Todo> todos = [];
  bool loading = true;

  // Palette: pastel + neon accent
  final List<Color> palette = [
    const Color(0xFFB388FF), // violet pastel
    const Color(0xFF80D8FF), // sky pastel
    const Color(0xFFFFC1E3), // pink pastel
    const Color(0xFFB9F6CA), // mint pastel
    const Color(0xFFFFF59D), // yellow pastel
    const Color(0xFFFFAB91), // coral
  ];

  final List<String> categories = [
    'Personal',
    'Work',
    'Shopping',
    'Health',
    'Study',
  ];

  late AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _load();
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    final data = await db.getTodos();
    await Future.delayed(
      const Duration(milliseconds: 180),
    ); // small delay for nicer entrance
    setState(() {
      todos = data;
      loading = false;
    });
  }

  // generate unique pastel/neon color
  Color _randomColor() => palette[Random().nextInt(palette.length)];

  // add or edit dialog
  Future<void> _showAddEdit({Todo? editTodo}) async {
    final isEdit = editTodo != null;
    final titleCtrl = TextEditingController(
      text: isEdit ? editTodo!.title : '',
    );
    final descCtrl = TextEditingController(
      text: isEdit ? editTodo!.description : '',
    );
    String selectedCategory = isEdit ? editTodo!.category : categories[0];
    Color chosenColor =
        isEdit ? Color(int.parse(editTodo!.color)) : _randomColor();

    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with gradient
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isEdit ? 'Edit Task' : 'Add New Task',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),

                  // category + color pick row
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedCategory,
                          items:
                              categories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                          onChanged:
                              (v) => selectedCategory = v ?? categories[0],
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // color pick preview and quick cycle
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            chosenColor = _randomColor();
                          });
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: chosenColor,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: chosenColor.withOpacity(0.4),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.color_lens_outlined,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final title = titleCtrl.text.trim();
                          if (title.isEmpty) return; // simple validation
                          final desc = descCtrl.text.trim();
                          if (isEdit) {
                            final updated = Todo(
                              id: editTodo!.id,
                              title: title,
                              description: desc,
                              createdAt: editTodo.createdAt,
                              isCompleted: editTodo.isCompleted,
                              color: chosenColor.value.toString(),
                              category: selectedCategory,
                            );
                            await db.updateTodo(updated);
                          } else {
                            final t = Todo(
                              title: title,
                              description: desc,
                              createdAt: DateTime.now().toIso8601String(),
                              isCompleted: 0,
                              color: chosenColor.value.toString(),
                              category: selectedCategory,
                            );
                            await db.insertTodo(t);
                          }
                          await _load();
                          Navigator.pop(context);
                        },
                        child: Text(isEdit ? 'Save' : 'Add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggleComplete(Todo todo) async {
    final updated = Todo(
      id: todo.id,
      title: todo.title,
      description: todo.description,
      createdAt: todo.createdAt,
      isCompleted: todo.isCompleted == 1 ? 0 : 1,
      color: todo.color,
      category: todo.category,
    );
    await db.updateTodo(updated);
    _load();
  }

  Future<void> _deleteTodo(int id) async {
    await db.deleteTodo(id);
    _load();
  }

  // nice formatted date
  String _niceDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (e) {
      return iso.split('T').first;
    }
  }

  // build single glass card
  Widget _buildCard(Todo todo, int index) {
    final Color bg = Color(int.parse(todo.color));
    final bool done = todo.isCompleted == 1;
    // slightly darken for gradient overlay
    final Color shadowColor = bg.withOpacity(0.25);

    // entrance animation using TweenAnimationBuilder with delay based on index
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,

      builder: (context, val, child) {
        return Opacity(
          opacity: val,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - val)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Dismissible(
          key: Key(todo.id.toString()),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _deleteTodo(todo.id!),
          background: Container(
            decoration: BoxDecoration(
              color: Colors.redAccent,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(
              Icons.delete_forever,
              color: Colors.white,
              size: 30,
            ),
          ),
          child: GestureDetector(
            onTap: () => _showAddEdit(editTodo: todo),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  // soft pastel background with blur + glass overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [bg.withOpacity(0.95), bg.withOpacity(0.85)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: shadowColor,
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            // check control
                            GestureDetector(
                              onTap: () => _toggleComplete(todo),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 280),
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient:
                                      done
                                          ? const LinearGradient(
                                            colors: [
                                              Color(0xFF6A11CB),
                                              Color(0xFF2575FC),
                                            ],
                                          )
                                          : const LinearGradient(
                                            colors: [
                                              Colors.white30,
                                              Colors.white12,
                                            ],
                                          ),
                                  boxShadow:
                                      done
                                          ? [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.2,
                                              ),
                                              blurRadius: 8,
                                            ),
                                          ]
                                          : [],
                                ),
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    child:
                                        done
                                            ? const Icon(
                                              Icons.check,
                                              key: ValueKey('checked'),
                                              color: Colors.white,
                                            )
                                            : const Icon(
                                              Icons.circle_outlined,
                                              key: ValueKey('unchecked'),
                                              color: Colors.white70,
                                            ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // text area
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // title + category badge row
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          todo.title,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                            decoration:
                                                done
                                                    ? TextDecoration.lineThrough
                                                    : TextDecoration.none,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.14),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          todo.category,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 6),
                                  Text(
                                    todo.description.isEmpty
                                        ? 'No description'
                                        : todo.description,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 14,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 12,
                                        color: Colors.white70,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _niceDate(todo.createdAt),
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // small neon top-right accent
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.65),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                          BoxShadow(
                            color: bg.withOpacity(0.35),
                            blurRadius: 18,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // main scaffold UI: neon-gradient background + cards
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // gradient background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // softly glowing background shapes (neon blobs)
              Positioned(
                left: -80,
                top: -120,
                child: _glowCircle(
                  260,
                  const Color(0xFF8E2DE2).withOpacity(0.12),
                ),
              ),
              Positioned(
                right: -60,
                top: 60,
                child: _glowCircle(
                  200,
                  const Color(0xFF00C6FF).withOpacity(0.10),
                ),
              ),
              Positioned(
                left: 20,
                bottom: -80,
                child: _glowCircle(
                  220,
                  const Color(0xFFFF6A88).withOpacity(0.08),
                ),
              ),

              // main content
              Column(
                children: [
                  // header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 18,
                    ),
                    child: Row(
                      children: [
                        // app title with neon underline
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Text(
                                  'Glow',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 28,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Tasks',
                                  style: TextStyle(
                                    color: Color(0xFF88F7FF),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 28,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: 110,
                              height: 6,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF6A11CB),
                                    Color(0xFF2575FC),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),

                        // quick filters (icons)
                        IconButton(
                          onPressed: () async {
                            // example quick add sample tasks for fun
                            await db.insertTodo(
                              Todo(
                                title: 'Sample Task',
                                description: 'This is a neon sample',
                                createdAt: DateTime.now().toIso8601String(),
                                isCompleted: 0,
                                color: _randomColor().value.toString(),
                                category:
                                    categories[Random().nextInt(
                                      categories.length,
                                    )],
                              ),
                            );
                            _load();
                          },
                          icon: const Icon(
                            Icons.auto_awesome,
                            color: Color(0xFF88F7FF),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            // clear all (dangerous) - keep it as quick dev helper
                            // WARNING: in production you should ask confirm dialog
                            final list = await db.getTodos();
                            for (final t in list) {
                              await db.deleteTodo(t.id!);
                            }
                            _load();
                          },
                          icon: const Icon(
                            Icons.delete_sweep,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // cards list area
                  Expanded(
                    child:
                        loading
                            ? const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )
                            : Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              child:
                                  todos.isEmpty
                                      ? Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.rocket_launch,
                                              size: 64,
                                              color: Color(0xFF88F7FF),
                                            ),
                                            const SizedBox(height: 12),
                                            const Text(
                                              'No tasks yet',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 18,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(
                                                  0xFF6A11CB,
                                                ),
                                              ),
                                              onPressed: () => _showAddEdit(),
                                              child: const Text(
                                                'Create your first task',
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                      : RefreshIndicator(
                                        onRefresh: _load,
                                        color: const Color(0xFF88F7FF),
                                        child: ListView.builder(
                                          padding: const EdgeInsets.only(
                                            top: 8,
                                            bottom: 120,
                                          ),
                                          itemCount: todos.length,
                                          itemBuilder: (context, i) {
                                            final t = todos[i];
                                            return _buildCard(t, i);
                                          },
                                        ),
                                      ),
                            ),
                  ),
                ],
              ),

              // bottom-right glowing FAB
              Positioned(
                right: 18,
                bottom: 24,
                child: GestureDetector(
                  onTap: () => _showAddEdit(),
                  child: AnimatedBuilder(
                    animation: _fabController,
                    builder: (context, child) {
                      final glow = (_fabController.value * 0.6) + 0.4;
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // outer glow
                          Container(
                            width: 86,
                            height: 86,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF6A11CB,
                                  ).withOpacity(0.12 * glow),
                                  blurRadius: 30 * glow,
                                  spreadRadius: 6 * glow,
                                ),
                                BoxShadow(
                                  color: const Color(
                                    0xFF2575FC,
                                  ).withOpacity(0.10 * glow),
                                  blurRadius: 40 * glow,
                                  spreadRadius: 8 * glow,
                                ),
                              ],
                            ),
                          ),

                          // inner glossy button
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF88F7FF), Color(0xFF6A11CB)],
                              ),
                              borderRadius: BorderRadius.circular(45),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 36,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // helper for neon blobs
  Widget _glowCircle(double size, Color c) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [c.withOpacity(1.0), c.withOpacity(0.0)],
          radius: 0.6,
        ),
      ),
    );
  }
}
