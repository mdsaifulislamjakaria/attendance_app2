import 'package:apps2/LoginPage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Studenthomepage extends StatefulWidget {
  const Studenthomepage({super.key});

  @override
  State<Studenthomepage> createState() => _StudenthomepageState();
}

class _StudenthomepageState extends State<Studenthomepage> {
  final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

  Future<void> _giveAttendance(String teacherId, String courseId) async {
    if (currentUserId == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(teacherId)
          .collection('courses')
          .doc(courseId)
          .collection('attendance')
          .doc(currentUserId)
          .set({
        'studentId': currentUserId,
        'studentEmail': FirebaseAuth.instance.currentUser?.email,
        'givenAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Attendance submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error giving attendance: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dash Board'),
        centerTitle: true,
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => Loginpage(),
                ),
              );
            },
          ),
        ],
      ),
      body: currentUserId == null
          ? const Center(child: Text('User not logged in'))
          : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUserId)
            .collection('enrolledCourses')
            .orderBy('joinedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No enrolled courses yet.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final enrolledCourses = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12.0),
            itemCount: enrolledCourses.length,
            itemBuilder: (context, index) {
              var courseData = enrolledCourses[index].data() as Map<String, dynamic>;
              String teacherId = courseData['teacherId'] ?? '';
              String courseId = courseData['courseId'] ?? '';

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 4.0,
                        ),
                        leading: const CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.green,
                          child: Icon(Icons.book, color: Colors.white),
                        ),
                        title: Text(
                          courseData['courseName'] ?? 'No Name',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'Course Code: ${courseData['courseCode'] ?? 'N/A'}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        trailing: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .doc(teacherId)
                              .collection('courses')
                              .doc(courseId)
                              .collection('attendance_sessions')
                              .snapshots(),
                          builder: (context, totalSessionsSnapshot) {
                            int totalSessions = totalSessionsSnapshot.hasData
                                ? totalSessionsSnapshot.data!.docs.length
                                : 0;

                            return StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(teacherId)
                                  .collection('courses')
                                  .doc(courseId)
                                  .collection('attendance')
                                  .where('studentId', isEqualTo: currentUserId)
                                  .snapshots(),
                              builder: (context, studentAttendanceSnapshot) {
                                int presentCount = studentAttendanceSnapshot.hasData
                                    ? studentAttendanceSnapshot.data!.docs.length
                                    : 0;

                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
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
                                      fontSize: 13,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),

                      StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(teacherId)
                            .collection('courses')
                            .doc(courseId)
                            .snapshots(),
                        builder: (context, courseSnapshot) {
                          if (!courseSnapshot.hasData || !courseSnapshot.data!.exists) {
                            return const SizedBox();
                          }

                          var courseDetails = courseSnapshot.data!.data() as Map<String, dynamic>?;
                          bool isAttendanceOpen = courseDetails?['isAttendanceOpen'] ?? false;

                          if (isAttendanceOpen) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                  icon: const Icon(Icons.check_circle, color: Colors.white),
                                  label: const Text(
                                    'Give Attendance',
                                    style: TextStyle(color: Colors.white, fontSize: 16),
                                  ),
                                  onPressed: () => _giveAttendance(teacherId, courseId),
                                ),
                              ),
                            );
                          }

                          return const SizedBox();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}