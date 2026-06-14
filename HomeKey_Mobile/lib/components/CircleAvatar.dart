import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Circleavatar extends StatefulWidget {
  final Function(File pickedImage) onImageSelected;

  const Circleavatar({super.key, required this.onImageSelected});

  @override
  State<Circleavatar> createState() => _CircleavatarState();
}

class _CircleavatarState extends State<Circleavatar> {
  File? _image;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
      widget.onImageSelected(_image!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey.shade200,
            backgroundImage: _image != null
                ? FileImage(_image!)
                : const AssetImage("pictures/person.png") as ImageProvider,
          ),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 35, width: 35,
              decoration: BoxDecoration(
                color: Colors.pink.shade100,
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}