import 'package:apps2/LoginPage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:apps2/CourseDetailsPage.dart';

class Teacherhomepage extends StatefulWidget {
  const Teacherhomepage({super.key});

  @override
  State<Teacherhomepage> createState() => _HomepageState();
}

class _HomepageState extends State<Teacherhomepage> {
  final TextEditingController coursenameController=TextEditingController();
  final TextEditingController coursecodeController=TextEditingController();

  User? currentuser= FirebaseAuth.instance.currentUser;

  @override
  void dispose(){
    coursenameController.dispose();
    coursecodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text('HomePage'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: (){
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => Loginpage(),
                ),
              );
            },

            icon: Icon(Icons.logout_outlined),
          ),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(currentuser!.uid).collection('courses').orderBy('createdAt',descending: true).snapshots(),
        builder: (context,snapshot){
          if(snapshot.connectionState==ConnectionState.waiting){
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if(!snapshot.hasData || snapshot.data!.docs.isEmpty){
            return const Center(
              child: Text('Empty'),
            );
          }

          final courses=snapshot.data!.docs;
          return ListView.builder(
            itemCount: courses.length,
            itemBuilder: (context,index){
              var CourseId=snapshot.data!.docs[index];
              var courseData=courses[index].data() as Map<String,dynamic>;
              String courseId=CourseId.id;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10,vertical: 5),
                child: ListTile(
                  leading: const Icon(Icons.book,color: Colors.teal),
                  title: Text(courseData['courseName']??''),
                  subtitle: Text('Code : ${courseData['courseCode']}'??''),

                  onTap: (){
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Coursedetailspage(
                          courseName: courseData['courseName'], courseCode: courseData['courseCode'], courseId: courseId,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      
      floatingActionButton: ElevatedButton(
        onPressed: (){
          showDialog(
            context: context,
            barrierDismissible: true,
            barrierColor: Colors.black54,
            builder: (BuildContext context){
              return AlertDialog(
                title: Text('Create Course'),

                content: SingleChildScrollView(
                  child: Center(
                    child: Column(
                      children: [
                        Container(
                          height: 80,
                          width: 300,
                          margin: EdgeInsets.all(6),
                          padding: EdgeInsets.all(5),
                          child: TextField(
                            controller: coursenameController,
                            obscureText: false,
                            maxLength: 20,
                            decoration: InputDecoration(
                              hintText: 'Course Name',
                            ),
                          ),
                        ),

                        const SizedBox(height: 5),

                        Container(
                          height: 80,
                          width: 300,
                          margin: EdgeInsets.all(6),
                          padding: EdgeInsets.all(5),
                          child: TextField(
                            controller: coursecodeController,
                            obscureText: false,
                            maxLength: 20,
                            decoration: InputDecoration(
                              hintText: 'Course Code',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                actions: [
                  TextButton(
                    onPressed: (){
                      Navigator.pop(context,);
                    },

                    child: Text('Cancel'),
                  ),

                  const SizedBox(width: 10),

                  ElevatedButton(
                    onPressed: () async {
                      String name=coursenameController.text.trim();
                      String code=coursecodeController.text.trim();

                      if(name.isNotEmpty && code.isNotEmpty){
                        await FirebaseFirestore.instance.collection('users').doc(currentuser!.uid).collection('courses').add({
                          'courseName': name,
                          'courseCode': code,
                          'createdAt': Timestamp.now(),
                        });

                        if(mounted){
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Course Created Successfully'),
                              duration: Duration(seconds: 3),
                              backgroundColor: Colors.green,
                            ),
                          );

                          Navigator.pop(context,);
                        }
                      }
                      else{
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.red,
                            content: Text('Fill both input box'),
                            duration: Duration(seconds: 3),
                          ),
                        );
                      }
                    },

                    child: Text('Create'),
                  ),
                ],
              );
            },
          );
        },

        child: Text('Add Course'),
      ),
    );
  }
}
