import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/bloc/post_bloc.dart';
import '../../logic/bloc/post_event.dart';
import '../../logic/bloc/post_state.dart';
import 'post_form.dart';
import 'package:intl/intl.dart';


class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PostBloc, PostState>(
      listener: (context, state) {
        if (state is PostCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Text('Post created successfully',
               style: TextStyle(color: Colors.black87,
              fontSize: 20,
              fontWeight: FontWeight.w300)),
            ],
          ),
          backgroundColor: Colors.amber.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: Duration(seconds: 2),
          elevation: 8,),
          );
        } else if (state is PostUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Text('Post updated successfully',
               style: TextStyle(color: Colors.black87,
              fontSize: 20,
              fontWeight: FontWeight.w300)),
            ],
          ),
          backgroundColor: Colors.amber.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: Duration(seconds: 2),
          elevation: 8,),
          );
        } else if (state is PostDeleted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Text('Post deleted successfully',
               style: TextStyle(color: Colors.black87,
              fontSize: 20,
              fontWeight: FontWeight.w300)),
            ],
          ),
          backgroundColor: Colors.amber.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: Duration(seconds: 2),
          elevation: 8,),
          );
        } else if (state is PostError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${state.message}')),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "Posts",
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
          ),
          backgroundColor: Colors.cyan,
        ),
      body: BlocBuilder<PostBloc, PostState>(
        builder: (context, state) {
          if (state is PostLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PostLoaded) {
            final List<Color> postColors = [
              Colors.cyan.shade50,
              Colors.amber.shade50,
              Colors.green.shade50,
              Colors.pink.shade50,
              Colors.orange.shade50,
              Colors.purple.shade50,
            ];
            return ListView.builder(
              itemCount: state.posts.length,
              itemBuilder: (_, index) {
                final post = state.posts[index];
                return Card(
                  color: postColors[index % postColors.length],
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 2,
                  child: ListTile(
                    title: Text(post.title),
                    subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(post.body),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.only(left: 100),
                            child: Text(
                              'Created on: ${DateFormat('yyyy-MM-dd – kk:mm').format(post.createdAt)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    onTap:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => BlocProvider.value(
                                  value: context.read<PostBloc>(),
                                  child: PostForm(post: post),
                                ),
                          ),
                        ),
                    trailing: IconButton(
                      onPressed:
                          () =>
                              context.read<PostBloc>().add(DeletePost(post.id)),
                      icon: Icon(Icons.delete, color: Colors.redAccent),
                    ),
                  ),
                );
              },
            );
          } else if (state is PostError) {
            return Center(child: Text(state.message));
          }
          return Container();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => BlocProvider.value(
                      value: context.read<PostBloc>(),
                      child: PostForm(),
                    ),
              ),
            ),
        child: Icon(Icons.add),
      ),
    ),
    );
  }
}
