import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'api_service.dart';

void main() {
  runApp(const StudentApp());
}

class StudentApp extends StatelessWidget {
  const StudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Registration',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090D16),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
          secondary: Color(0xFF7C3AED),
          surface: Color(0xFF131C2E),
        ),
        useMaterial3: true,
      ),
      home: const StudentHomeScreen(),
    );
  }
}

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> with SingleTickerProviderStateMixin {
  late Future<List<dynamic>> _studentList;
  late AnimationController _floatingController;

  @override
  void initState() {
    super.initState();
    _refreshStudentList();
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatingController.dispose();
    super.dispose();
  }

  void _refreshStudentList() {
    setState(() {
      _studentList = ApiService.getStudents();
    });
  }

  void _openForm({Map<String, dynamic>? student}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF131C2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StudentFormSheet(
        student: student,
        onSave: () {
          _refreshStudentList();
        },
      ),
    );
  }

  void _deleteStudent(int id) async {
    bool success = await ApiService.deleteStudent(id);
    if (success) {
      _refreshStudentList();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Student deleted successfully', style: TextStyle(color: Colors.black)),
          backgroundColor: Color(0xFF00E5FF),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete student')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.bolt, color: Color(0xFF00E5FF)),
            SizedBox(width: 8),
            Text(
              'STUDENT NEXUS',
              style: TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.w900, letterSpacing: 1.5),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF131C2E),
        elevation: 10,
        shadowColor: const Color(0xFF00E5FF).withOpacity(0.2),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
            onPressed: _refreshStudentList,
            tooltip: 'Refresh List',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF090D16), Color(0xFF111927)],
          ),
        ),
        child: FutureBuilder<List<dynamic>>(
          future: _studentList,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF00E5FF),
                  strokeWidth: 3,
                ),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'Error: ${snapshot.error}\n\nMake sure Django backend is running at http://127.0.0.1:8000',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 16),
                  ),
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_open_rounded, size: 80, color: const Color(0xFF00E5FF).withOpacity(0.4)),
                    const SizedBox(height: 16),
                    const Text('No records found in database.', style: TextStyle(fontSize: 18, color: Colors.white60)),
                  ],
                ),
              );
            }

            final students = snapshot.data!;
            return ListView.builder(
              itemCount: students.length,
              padding: const EdgeInsets.all(16.0),
              itemBuilder: (context, index) {
                final student = students[index];
                return TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 300 + (index * 100)),
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(0, 40 * (1 - value)),
                      child: Opacity(
                        opacity: value,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131C2E).withOpacity(0.8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.3)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E5FF).withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor: const Color(0xFF00E5FF).withOpacity(0.15),
                        child: const Icon(Icons.person_outline_rounded, color: Color(0xFF00E5FF), size: 28),
                      ),
                      title: Text(
                        student['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoRow(Icons.book_outlined, student['course'] ?? ''),
                            const SizedBox(height: 4),
                            _buildInfoRow(Icons.email_outlined, student['email'] ?? ''),
                            const SizedBox(height: 4),
                            _buildInfoRow(Icons.phone_outlined, student['phone'] ?? ''),
                          ],
                        ),
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, color: Colors.amberAccent),
                            onPressed: () => _openForm(student: student),
                            tooltip: 'Edit',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                            onPressed: () => _deleteStudent(student['id']),
                            tooltip: 'Delete',
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _floatingController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, math.sin(_floatingController.value * 2 * math.pi) * 6),
            child: child,
          );
        },
        child: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          backgroundColor: const Color(0xFF00E5FF),
          foregroundColor: Colors.black,
          elevation: 8,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Register Student', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF00E5FF).withOpacity(0.7)),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }
}

class StudentFormSheet extends StatefulWidget {
  final Map<String, dynamic>? student;
  final VoidCallback onSave;

  const StudentFormSheet({super.key, this.student, required this.onSave});

  @override
  State<StudentFormSheet> createState() => _StudentFormSheetState();
}

class _StudentFormSheetState extends State<StudentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _name, _email, _course, _phone;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _name = widget.student?['name'] ?? '';
    _email = widget.student?['email'] ?? '';
    _course = widget.student?['course'] ?? '';
    _phone = widget.student?['phone'] ?? '';
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      final data = {
        'name': _name,
        'email': _email,
        'course': _course,
        'phone': _phone,
      };

      bool success;
      if (widget.student == null) {
        success = await ApiService.addStudent(data);
      } else {
        success = await ApiService.updateStudent(widget.student!['id'], data);
      }

      setState(() => _isLoading = false);

      if (success) {
        widget.onSave();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.student == null ? 'Student registered successfully' : 'Student updated successfully'),
            backgroundColor: const Color(0xFF00E5FF),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Operation failed. Check input details.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.student == null ? 'Register New Student' : 'Edit Student Details',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF00E5FF)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _name,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.person, color: Color(0xFF00E5FF)),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF00E5FF))),
                ),
                validator: (val) => val!.isEmpty ? 'Please enter name' : null,
                onSaved: (val) => _name = val!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _email,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.email, color: Color(0xFF00E5FF)),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF00E5FF))),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (val) => val!.isEmpty ? 'Please enter email' : null,
                onSaved: (val) => _email = val!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _course,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Course',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.book, color: Color(0xFF00E5FF)),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF00E5FF))),
                ),
                validator: (val) => val!.isEmpty ? 'Please enter course' : null,
                onSaved: (val) => _course = val!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _phone,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.phone, color: Color(0xFF00E5FF)),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF00E5FF))),
                ),
                keyboardType: TextInputType.phone,
                validator: (val) => val!.isEmpty ? 'Please enter phone number' : null,
                onSaved: (val) => _phone = val!,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2)) 
                    : const Icon(Icons.save),
                label: Text(
                  widget.student == null ? 'Register Student' : 'Update Student',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}