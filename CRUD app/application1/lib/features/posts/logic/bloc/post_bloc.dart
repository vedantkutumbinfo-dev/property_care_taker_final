import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/post.dart';
import '../../data/repository/post_repository.dart';
import 'post_event.dart';
import 'post_state.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  
  final PostRepository repository;

  PostBloc(this.repository) : super(PostIntial()) {
    
    on<LoadPosts>((event, emit) async {
      emit(PostLoading());
      try {
      
        final cachedPosts = await repository.getCachedPosts();
        cachedPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
        if (cachedPosts.isNotEmpty) {
          emit(PostLoaded(cachedPosts));
        }

        final posts = await repository.fetchPosts();
        emit(PostLoaded(posts));
      
      } catch (e) {
        emit(PostError(e.toString()));
      }
    });

    on<AddPost>((event, emit) async {
      if (state is PostLoaded) {
        
        final currentPosts = (state as PostLoaded).posts;
        
        try {
          final createdPost = await repository.creatPost(event.post);
          final updatedPosts = List<Post>.from(currentPosts)..insert(0,createdPost);
          
          updatedPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          await repository.cachePosts(updatedPosts); 
          emit(PostCreated());
          await Future.delayed(Duration.zero);
          emit(PostLoaded(updatedPosts));

        } catch (e) {
          emit(PostError(e.toString()));
        }
      }
    });

    on<UpdatePost>((event, emit) async {
  
      if (state is PostLoaded) {
  
        final currentPosts = (state as PostLoaded).posts;
  
        try {
          final updatedPost = await repository.updatePost(event.post);
  
          final updatedPosts =
              currentPosts.map((post) {
                return post.id == updatedPost.id ? updatedPost : post;
              }).toList();
          emit(PostUpdated());
          await Future.delayed(Duration.zero);
          emit(PostLoaded(updatedPosts));
  
          log("Post updated: ${updatedPost.id}");
  
        } catch (e) {
          emit(PostError(e.toString()));
        }
      }
    });

    on<DeletePost>((event, emit) async {
   
      if (state is PostLoaded) {
   
        final currentPosts = (state as PostLoaded).posts;
   
        try {
   
          await repository.deletePost(event.id);
   
          final updatedPosts =
              currentPosts.where((post) => post.id != event.id).toList();
          emit(PostDeleted());
          await Future.delayed(Duration.zero);
          emit(PostLoaded(updatedPosts));
          log("Post with id ${event.id} deleted successfully.");
        } catch (e) {
          log('Delete failed: $e');
          emit(PostError(e.toString()));
        }
      }
    });
  }
}
