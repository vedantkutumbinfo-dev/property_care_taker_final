import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/posts/data/repository/post_repository.dart';
import 'features/posts/logic/bloc/post_bloc.dart';
import 'features/posts/logic/bloc/post_event.dart';
import 'features/posts/presentation/pages/home_page.dart';

void main() {
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  final _postRepository = PostRepository();
  MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "KutumbInfo CRUD App",
      debugShowCheckedModeBanner: false,
      home: BlocProvider(
        create: (_) => PostBloc(_postRepository)..add((LoadPosts())),
          child: HomePage(),
        ),
    );
  }
}
