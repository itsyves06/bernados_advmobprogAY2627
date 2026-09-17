import 'dart:convert';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/user.dart';

ValueNotifier<UserService> userService = ValueNotifier(UserService());

enum LoginType { dummyJson, firebase }

class UserService {
  Map<String, dynamic> data = {};

  Future<Map<String, dynamic>> loginUser(String username, String password) async {
    final response = await post(
      Uri.parse('$host/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'expiresInMins': 60,
      }),
    );
  
    if (response.statusCode == 200) {
      data = jsonDecode(response.body);
      await saveUserData(data);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('loginType', LoginType.dummyJson.name);
      return data;
    } else {
      throw Exception(response.body);
    }
  }
  
  Future<List<dynamic>> getAllUsers() async {
    final response = await http.get(Uri.parse(usersUrl));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body); 
      return data['users'] ?? [];
    } else {
      throw Exception('Failed to load users');
    }
  }

  // This saves user data to SharedPreferences with the user ID as a prefix for profile details, ensuring isolation between different users
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    final user = User.fromJson(userData);
    final userId = user.id;
    
    //This saves the user data with the user ID
    await prefs.setString('id', userId);
    await prefs.setString('active_userId', userId);
    await prefs.setString('username', user.username);
    await prefs.setString('email', user.email);

    // This saves the profile details with the user ID
    await prefs.setString('${userId}_firstName', user.firstName);
    await prefs.setString('${userId}_lastName', user.lastName);
    await prefs.setInt('${userId}_age', user.age);
    await prefs.setString('${userId}_contactNo', user.contactNo);

    await prefs.setString('image', user.image);
    await prefs.setString('accessToken', user.accessToken);
    await prefs.setString('refreshToken', user.refreshToken);

    if (userData.containsKey('token')) {
      await prefs.setString('token', userData['token'] ?? '');
    } else if (user.accessToken.isNotEmpty) {
      await prefs.setString('token', user.accessToken);
    }
  }

  // This retrieves user data based on the currently active user ID
  Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final user = currentUser;
    final userId = user?.uid ?? prefs.getString('active_userId') ?? prefs.getString('id') ?? '';

    return {
      'id': userId,
      'username': prefs.getString('username') ?? user?.displayName ?? '',
      'email': prefs.getString('email') ?? user?.email ?? '',
      'firstName': prefs.getString('${userId}_firstName') ?? prefs.getString('firstName') ?? '',
      'lastName': prefs.getString('${userId}_lastName') ?? prefs.getString('lastName') ?? '',
      'age': prefs.getInt('${userId}_age') ?? prefs.getInt('age') ?? 0,
      'contactNo': prefs.getString('${userId}_contactNo') ?? prefs.getString('contactNo') ?? '',
      'image': prefs.getString('image') ?? '',
      'accessToken': prefs.getString('accessToken') ?? '',
      'refreshToken': prefs.getString('refreshToken') ?? '',
      'token': prefs.getString('token') ?? prefs.getString('accessToken') ?? '',
      'loginType': prefs.getString('loginType') ?? LoginType.dummyJson.name,
    };
  }

  Future<LoginType> getLoginType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('loginType') == LoginType.firebase.name
        ? LoginType.firebase
        : LoginType.dummyJson;
  }

  // This saves profile details provided during signup with the active user UID prefix
  Future<void> saveProfileDetails({
    required String firstName,
    required String lastName,
    required int age,
    required String contactNo,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final user = currentUser;
    final userId = user?.uid ?? prefs.getString('active_userId') ?? prefs.getString('id') ?? '';

    if (userId.isNotEmpty) {
      await prefs.setString('${userId}_firstName', firstName.trim());
      await prefs.setString('${userId}_lastName', lastName.trim());
      await prefs.setInt('${userId}_age', age);
      await prefs.setString('${userId}_contactNo', contactNo.trim());
    }
  }

  Future<User> getUser() async {
    final userData = await getUserData();
    return User.fromJson(userData);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken') ?? prefs.getString('token');
    return (token != null && token.isNotEmpty) || currentUser != null;
  }

  // Safely logs out without wiping individual user profile data storage
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await firebaseAuth.signOut();
      
      // Only remove session flags, keeping '${userId}_*' profile data intact on the device
      await prefs.remove('active_userId');
      await prefs.remove('id');
      await prefs.remove('email');
      await prefs.remove('username');
      await prefs.remove('accessToken');
      await prefs.remove('refreshToken');
      await prefs.remove('token');
      await prefs.remove('loginType');
    } catch (e) {
      throw Exception('Failed to log out: $e');
    }
  }

  // This is the Firebase Auth instance used for authentication operations

  final fb_auth.FirebaseAuth firebaseAuth = fb_auth.FirebaseAuth.instance;

  fb_auth.User? get currentUser => firebaseAuth.currentUser;

  Stream<fb_auth.User?> get authStateChanges => firebaseAuth.authStateChanges();

  Future<fb_auth.UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final prefs = await SharedPreferences.getInstance();
    final userId = credential.user?.uid ?? '';
    
    await prefs.setString('loginType', LoginType.firebase.name);
    await prefs.setString('active_userId', userId);
    await prefs.setString('id', userId);
    await prefs.setString('email', credential.user?.email ?? email);
    await prefs.setString('username', credential.user?.displayName ?? '');
    return credential;
  }

  Future<fb_auth.UserCredential> createAccount({
    required String email,
    required String password,
  }) async {
    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final prefs = await SharedPreferences.getInstance();
    final userId = credential.user?.uid ?? '';
    
    await prefs.setString('loginType', LoginType.firebase.name);
    await prefs.setString('active_userId', userId);
    await prefs.setString('id', userId);
    await prefs.setString('email', credential.user?.email ?? email);
    return credential;
  }

  Future<void> signOut() async {
    await logout();
  }

  Future<void> updateUsername({required String username}) async {
    await currentUser!.updateDisplayName(username);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username.trim());
  }

  Future<void> deleteAccount({
    required String email,
    required String password,
  }) async {
    fb_auth.AuthCredential credential = fb_auth.EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    await currentUser!.reauthenticateWithCredential(credential);
    await currentUser!.delete();
    await logout();
  }

  Future<void> resetPasswordFromCurrentPassword({
    required String currentPassword,
    required String newPassword,
    required String email,
  }) async {
    fb_auth.AuthCredential credential = fb_auth.EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );

    await currentUser!.reauthenticateWithCredential(credential);
    await currentUser!.updatePassword(newPassword);
  }
}