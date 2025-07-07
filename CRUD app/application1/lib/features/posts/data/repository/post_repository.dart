import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/post.dart';
import 'package:shared_preferences/shared_preferences.dart';


class PostRepository {

  // final String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';
    final String _baseUrl = 'https://dummyjson.com/posts';


  Future<void> cachePosts(List<Post> posts) async {
    final prefs = await SharedPreferences.getInstance();
    final postJsonList = posts.map((p) => json.encode(p.toJson())).toList();
    await prefs.setStringList('cached_posts', postJsonList);
  }

  Future<List<Post>> getCachedPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final postJsonList = prefs.getStringList('cached_posts');
    if (postJsonList != null) {
      return postJsonList.map((jsonStr) {
        final jsonMap = json.decode(jsonStr);
        return Post.fromJson(jsonMap);
      }).toList();
    } else {
      return [];
    }
  }

  Future<List<Post>> fetchPosts() async{

     try {
      log(">>> [fetchPosts] Calling API: $_baseUrl");
    final response = await http.get(Uri.parse(_baseUrl));

    // if(response.statusCode == 200){
    //   final List data = json.decode(response.body);
    if (response.statusCode == 200) {
      final Map<String, dynamic> root = json.decode(response.body);

      final List<dynamic> data = root['posts'] as List<dynamic>;

      return data.map((json) => Post.fromJson(json)).toList();
    }
    else{
      log(">>> [fetchPosts] Error: Status ${response.statusCode}"); 
      throw Exception("Faliled to load posts");
    }
    } on SocketException catch (e) {
      log(">>> [fetchPosts] SocketException: $e");
      throw Exception("No internet connection.");
    } catch (e) {
      log(">>> [fetchPosts] Unknown Error: $e");
      throw Exception("Something went wrong while fetching posts.");
    }
  }

  Future<Post> creatPost(Post post) async{
    final response = await http.post(
      Uri.parse(_baseUrl),
      //Uri.parse('https://jsonplaceholder.typicode.com/posts'),
      body: json.encode(post.toJson()), 
      headers: {
        'Accept' : 'application/json',
        'Content-Type': 'application/json'
      },
    );
    if (response.statusCode == 201) {
      return Post.fromJson(json.decode(response.body));
    } else {
      throw Exception("Failed to create post");
    }  }

  Future<Post> updatePost(Post post) async{
    final response = await http.put(
      Uri.parse('$_baseUrl/${post.id}'),
      body: json.encode(post.toJson()),
      headers: {'Content-Type' : 'application/json'},
    );
    if (response.statusCode == 200) {
      return Post.fromJson(json.decode(response.body));
    } else {
      throw Exception("Failed to update post");
    }
  } 

  Future<void> deletePost(int id) async{

    final response = await http.delete(Uri.parse('$_baseUrl/$id'));
    if(response.statusCode != 200 && response.statusCode != 204){
      throw Exception("Delete failed");
    }
  }
}
