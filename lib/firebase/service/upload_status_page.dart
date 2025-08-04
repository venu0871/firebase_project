import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../models/status_model.dart';

class UploadStatusPage extends StatefulWidget {
  const UploadStatusPage({super.key});

  @override
  State<UploadStatusPage> createState() => _UploadStatusPageState();
}

class _UploadStatusPageState extends State<UploadStatusPage> {
  bool isLoading = false;
  File? _imageFile;
  final _textController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Upload images and Files')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.all(12),
                child: Column(
                  children: [
                    _imageFile == null
                        ? Text('No image chosen')
                        : Image.file(_imageFile!),
                    TextButton(
                      onPressed: pickImage,
                      child: Text('Choose image from gallery'),
                    ),
                    SizedBox(height: 5),
                    TextField(
                      controller: _textController,
                      decoration: InputDecoration(
                        labelText: 'Title',
                        hintText: 'Enter Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _messageController,
                      minLines: 3,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: 'Message',
                        hintText: 'Enter Message',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: uploadStatus,
                      child: Text('Upload Image'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<void> uploadStatus() async {
    if (_imageFile == null ||
        _textController.text.isEmpty ||
        _messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields and select an image')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final docId = FirebaseFirestore.instance.collection('statuses').doc().id;

      final ref = FirebaseStorage.instance
          .ref()
          .child('statuses')
          .child('$docId.jpg');

      await ref.putFile(_imageFile!);
      final downloadUrl = await ref.getDownloadURL();

      StatusModel statusModel = StatusModel(
        docId: docId,
        imageUrl: downloadUrl,
        title: _textController.text,
        message: _messageController.text,
      );

      await FirebaseFirestore.instance
          .collection('statuses')
          .doc(docId)
          .set(statusModel.toMap());

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Status uploaded successfully')));

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    } finally {
      setState(() {
        isLoading = false;
      });
      SizedBox(height: 20);
    }
  }
}
