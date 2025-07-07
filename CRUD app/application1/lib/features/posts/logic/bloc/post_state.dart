import 'package:equatable/equatable.dart';
import '../../data/models/post.dart';

abstract class PostState extends Equatable{
  
  @override
  List<Object?> get props =>[];
}

class PostIntial extends PostState{}

class PostLoading extends PostState{}
class PostCreated extends PostState {}

class PostUpdated extends PostState {}

class PostDeleted extends PostState {}


class PostLoaded extends PostState{

  final List<Post> posts;
  PostLoaded(this.posts);

  @override
  List<Object> get props => [posts];
}
class PostError extends PostState{

  final String message;
  PostError(this.message);

  @override
  List<Object> get props => [message]; 
}