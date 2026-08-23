import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService(); // This is an instance of the UserService class that will be used to fetch user data.
  User? _user;
  bool _isLoading = true;

  @override
  void initState() { 
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async { //This function fetches the user profile data and updates it.
    try {
      User fetchedUser = await _userService.getUser(); // This function fetches the user profile data from the UserService.
      setState(() { // This updates the state of the widget with the fetched user data and sets the loading state to false.
        _user = fetchedUser;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); //This retrieves the current theme of the application.
    final bool isDarkMode = theme.brightness == Brightness.dark; //This checks if the current theme is dark mode or not.

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_user != null ? _user!.firstName : 'Profile'), //This show s the user's first name in the app bar based the fetched user data.
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator()) // This shows a loading indicator while fetching user data.
          : _user == null
              ? const Center(child: Text('No user data found.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24.0),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDarkMode ? 0.2 : 0.05),
                              spreadRadius: 2,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundImage: NetworkImage(_user!.image),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '${_user!.firstName} ${_user!.lastName}', //This displays the user's full name based on the fetched user data.
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '@${_user!.username}', //This displays the user's username based on the fetched user data.
                              style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: theme.cardColor, //This sets the background color of the container based on the current theme.
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDarkMode ? 0.2 : 0.05), 
                              spreadRadius: 2,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.email_outlined, color: Colors.amber),
                              title: Text(
                                'Email',
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white : Colors.black87,
                                ),
                              ),
                              trailing: Text(
                                _user!.email, //This displays the user's email based on the fetched user data.
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white70 : Colors.grey,
                                ),
                              ),
                            ),
                            Divider(
                              height: 1, 
                              indent: 16, 
                              endIndent: 16,
                              color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                            ),
                            ListTile(
                              leading: const Icon(Icons.people_outline, color: Colors.amber),
                              title: Text(
                                'Gender',
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white : Colors.black87,
                                ),
                              ),
                              trailing: Text(
                                _user!.gender,
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white70 : Colors.grey,
                                ),
                              ),
                            ),
                            Divider(
                              height: 1, 
                              indent: 16, 
                              endIndent: 16,
                              color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                            ),
                            ListTile(
                              leading: const Icon(Icons.badge_outlined, color: Colors.amber),
                              title: Text(
                                'User ID',
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white : Colors.black87,
                                ),
                              ),
                              trailing: Text(
                                '#${_user!.id}', //This displays the user's ID based on the fetched user data.
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white70 : Colors.grey,
                                ),
                              ),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/cart',
                                  arguments: {'userId': _user!.id},
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDarkMode ? Colors.grey[800] : const Color.fromARGB(255, 63, 63, 62),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            await _userService.logout();
                            if (!mounted) return;
                            Navigator.pushReplacementNamed(context, '/signin');
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.logout, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Log Out',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}