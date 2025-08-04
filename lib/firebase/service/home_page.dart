import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dummy_project/firebase/service/registration_screen.dart';
import 'package:dummy_project/firebase/service/upload_status_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /* @override
  void initState() {
    super.initState();
    // I need to write on condition here but not come that one.
    FirebaseAuth.instance.onAuthStateChanged.listen((firebaseuser){
      if(firebaseuser == null){
        // user not logged in
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_)=>
        loginPage()), (Route<dynamic> rr)=>false);

        /// when ever user is not login then directly got to login page, if login would be in home page

      }else{
        // user already logged in
      }
    });
  }*/

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
        actions: [
          IconButton(
            onPressed: () {
              FirebaseAuth.instance.signOut().then((value) {
                Get.offAll(RegistrationScreen());
              });
            },
            icon: Icon(Icons.logout, size: 30),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("statuses").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No data'));
          }

          final statusList = snapshot.data!.docs;

          return ListView.builder(
            itemCount: statusList.length,
            itemBuilder: (context, index) {
              final doc = statusList[index];
              final data = doc.data() as Map<String, dynamic>;

              return ListTile(
                leading:
                    data['https://picsum.photos/seed/picsum/200/300'] != null
                    ? Image.network(
                        data['imageUrl'],
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      )
                    : Icon(Icons.image),
                title: Text(data['title'] ?? 'No title'),
                subtitle: Text(data['message'] ?? 'No message'),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => UploadStatusPage()),
          );
        },
        child: Icon(Icons.add_a_photo),
      ),
    );
  }
}
