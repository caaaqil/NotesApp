import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NotesPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  // controllers for text input
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  // Firestore collection
  final notesRef = FirebaseFirestore.instance.collection("notes");

  // holds note id when editing (null = add mode)
  String? editingNoteId;

  //  CREATE 
  void addNote() {
    notesRef.add({
      "title": titleController.text,
      "content": contentController.text,
    });

    titleController.clear();
    contentController.clear();
  }

  //  UPDATE 
  void updateNote() {
    if (editingNoteId == null) return;

    notesRef.doc(editingNoteId).update({
      "title": titleController.text,
      "content": contentController.text,
    });

    editingNoteId = null; 
    titleController.clear();
    contentController.clear();
  }

  // DELETE 
  void deleteNote(String id) {
    notesRef.doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notes CRUD (Firebase)"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // INPUT FIELDS
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(labelText: "Content"),
            ),
            const SizedBox(height: 10),

            // ADD / UPDATE BUTTON 
            ElevatedButton(
              onPressed: () {
                if (editingNoteId == null) {
                  addNote(); 
                } else {
                  updateNote(); 
                }
              },
              child: Text(
                editingNoteId == null ? "Add Note" : "Update Note",
              ),
            ),

            const SizedBox(height: 20),

            // READ DATA
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: notesRef.snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final notes = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];

                      return Card(
                        child: ListTile(
                          title: Text(note["title"]),
                          subtitle: Text(note["content"]),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // EDIT
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  titleController.text = note["title"];
                                  contentController.text = note["content"];
                                  editingNoteId = note.id;
                                },
                              ),
                              // DELETE
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => deleteNote(note.id),
                              ),
                            ],
                          ),
                        ),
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
