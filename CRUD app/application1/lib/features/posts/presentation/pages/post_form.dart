import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/bloc/post_bloc.dart';
import '../../logic/bloc/post_event.dart';
import '../../data/models/post.dart';

class PostForm extends StatefulWidget {
  final Post? post;
  const PostForm({super.key, this.post});

  @override
  State<PostForm> createState() => _PostFormState();
}

class _PostFormState extends State<PostForm> {
  final _formkey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  @override
  void initState() {
    _titleController = TextEditingController(text: widget.post?.title ?? '');
    _bodyController = TextEditingController(text: widget.post?.body ?? '');
    super.initState();
  }

  void _submit() {
    if (_formkey.currentState!.validate()) {
      final newPost = Post(
        id: widget.post?.id ?? 0,
        title: _titleController.text,
        body: _bodyController.text,
        userId: widget.post?.userId ??1,
        createdAt: widget.post?.createdAt ?? DateTime.now(),
      );
      log("Post created: ${newPost.toString()}");

      if (widget.post == null) {
        context.read<PostBloc>().add(AddPost(newPost));
      } else {
        context.read<PostBloc>().add(UpdatePost(newPost));
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.post == null ? 'Create Post' : 'Edit Post'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formkey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (value) => value!.isEmpty ? "Enter a title" : null,
              ),

              TextFormField(
                controller: _bodyController,
                decoration: const InputDecoration(labelText: "Body"),
                validator: (value) => value!.isEmpty ? "Enter a body" : null,
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 109, 44, 248), 
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  widget.post == null ? 'Create' : 'Update',
                  style: TextStyle(
                    color:
                        Colors.white, 
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
