import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart'; // for MediaType

class AddPlantPage extends StatefulWidget {
  final String ownerId;
  const AddPlantPage({super.key, required this.ownerId});

  @override
  State<AddPlantPage> createState() => _AddPlantPageState();
}

class _AddPlantPageState extends State<AddPlantPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  File? _image;

  Future<void> pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _image = File(pickedFile.path));
    }
  }

  Future<void> addPlant() async {
  var uri = Uri.parse("http://YOUR_IP:5000/api/plants/add");
  var request = http.MultipartRequest("POST", uri);

  request.fields["name"] = _nameController.text;
  request.fields["price"] = _priceController.text;
  request.fields["description"] = _descController.text;
  request.fields["ownerId"] = widget.ownerId;

  if (_image != null) {
    var mimeType = lookupMimeType(_image!.path)!.split('/');
    request.files.add(await http.MultipartFile.fromPath(
      "image",
      _image!.path,
      contentType: MediaType(mimeType[0], mimeType[1]),
      filename: path.basename(_image!.path), // note prefix
    ));
  }

  var res = await request.send();
  if (res.statusCode == 200) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Plant added successfully")),
    );
    Navigator.pop(context);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Error adding plant")),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Plant")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Plant Name"),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 10),
            _image == null
                ? const Text("No image selected")
                : Image.file(_image!, height: 150),
            ElevatedButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.image),
              label: const Text("Pick Image"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: addPlant,
              child: const Text("Add Plant"),
            ),
          ],
        ),
      ),
    );
  }
}
