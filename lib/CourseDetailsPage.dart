import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Coursedetailspage extends StatefulWidget {
  final String courseName;
  final String courseCode;
  final String courseId;

  const Coursedetailspage({
    super.key,
    required this.courseName,
    required this.courseCode,
    required this.courseId,
  });

  @override
  State<Coursedetailspage> createState() => _CoursedetailspageState();
}

class _CoursedetailspageState extends State<Coursedetailspage> {
  final TextEditingController _emailController = TextEditingController();
  final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
  bool _isLoading = false;
  bool _isAttendanceOpen = false;

  @override
  void initState() {
    super.initState();
    _listenAttendanceStatus();
  }

  void _listenAttendanceStatus() {
    if (currentUserId != null) {
      FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserId)
          .collection('courses')
          .doc(widget.courseId)
          .snapshots()
          .listen((docSnapshot) {
        if (docSnapshot.exists && mounted) {
          setState(() {
            _isAttendanceOpen = docSnapshot.data()?['isAttendanceOpen'] ?? false;
          });
        }
      });
    }
  }

  Future<void> _toggleAttendanceSession() async {
    if (currentUserId == null) return;

    bool newStatus = !_isAttendanceOpen;

    try {
      DocumentReference courseDoc = FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserId)
          .collection('courses')
          .doc(widget.courseId);

      if (newStatus) {
        DocumentReference newSession = courseDoc.collection('attendance_sessions').doc();

        await courseDoc.set({
          'isAttendanceOpen': true,
          'activeSessionId': newSession.id,
          'lastAttendanceStart': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        await newSession.set({
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await courseDoc.set({
          'isAttendanceOpen': false,
          'activeSessionId': FieldValue.delete(),
        }, SetOptions(merge: true));
      }

      _showSnackBar(
        newStatus ? 'Attendance Started!' : 'Attendance Closed!',
        newStatus ? Colors.green : Colors.orange,
      );
    } catch (e) {
      _showSnackBar('Error updating status: $e', Colors.red);
    }
  }

  Future<void> _addStudent() async {
    final String studentEmail = _emailController.text.trim().toLowerCase();

    if (studentEmail.isEmpty) {
      _showSnackBar('Please enter a student email', Colors.red);
      return;
    }

    if (currentUserId == null) {
      _showSnackBar('Teacher not logged in!', Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      QuerySnapshot userQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: studentEmail)
          .get();

      if (userQuery.docs.isEmpty) {
        _showSnackBar('No user found with this email!', Colors.red);
        return;
      }

      var userData = userQuery.docs.first.data() as Map<String, dynamic>;
      String userRole = userData['rule'] ?? userData['role'] ?? '';

      if (userRole == 'Teacher') {
        _showSnackBar('This email belongs to a Teacher! Cannot add as a student.', Colors.orange);
        return;
      } else if (userRole != 'Student') {
        _showSnackBar('Invalid user role.', Colors.red);
        return;
      }

      String studentId = userQuery.docs.first.id;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserId)
          .collection('courses')
          .doc(widget.courseId)
          .collection('students')
          .doc(studentId)
          .set({
        'email': studentEmail,
        'addedAt': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('users')
          .doc(studentId)
          .collection('enrolledCourses')
          .doc(widget.courseId)
          .set({
        'courseId': widget.courseId,
        'courseName': widget.courseName,
        'courseCode': widget.courseCode,
        'teacherId': currentUserId,
        'joinedAt': FieldValue.serverTimestamp(),
      });

      _emailController.clear();
      _showSnackBar('Student added successfully!', Colors.green);

    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.courseName),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _isAttendanceOpen ? Colors.red : Colors.green,
        icon: Icon(_isAttendanceOpen ? Icons.stop : Icons.play_arrow, color: Colors.white),
        label: Text(
          _isAttendanceOpen ? 'Stop Attendance' : 'Start Attendance',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        onPressed: _toggleAttendanceSession,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Course Code: ${widget.courseCode}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Enter Student Email',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  ),
                  onPressed: _isLoading ? null : _addStudent,
                  child: _isLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : const Text('Add', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
            const SizedBox(height: 25),

            const Text(
              'Enrolled Students:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(currentUserId)
                    .collection('courses')
                    .doc(widget.courseId)
                    .collection('attendance_sessions')
                    .snapshots(),
                builder: (context, totalSessionsSnapshot) {
                  int totalSessions = totalSessionsSnapshot.hasData
                      ? totalSessionsSnapshot.data!.docs.length
                      : 0;

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(currentUserId)
                        .collection('courses')
                        .doc(widget.courseId)
                        .collection('students')
                        .orderBy('addedAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text('No students added to this course yet.'),
                        );
                      }

                      final students = snapshot.data!.docs;

                      return ListView.builder(
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          var studentDoc = students[index];
                          String studentId = studentDoc.id;
                          String studentEmail = studentDoc['email'];

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Colors.green,
                                child: Icon(Icons.person, color: Colors.white),
                              ),
                              title: Text(studentEmail),
                              trailing: StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(currentUserId)
                                    .collection('courses')
                                    .doc(widget.courseId)
                                    .collection('attendance')
                                    .where('studentId', isEqualTo: studentId)
                                    .snapshots(),
                                builder: (context, attendanceSnapshot) {
                                  int presentCount = attendanceSnapshot.hasData
                                      ? attendanceSnapshot.data!.docs.length
                                      : 0;

                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.green),
                                    ),
                                    child: Text(
                                      '$presentCount / $totalSessions',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                        fontSize: 14,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}