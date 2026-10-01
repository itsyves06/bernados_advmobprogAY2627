import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService(); // This is an instance of the UserService class that provides methods to interact with user data and authentication.
  User? _user;
  LoginType _loginType = LoginType.dummyJson; // This variable will hold the login type (dummyJson or firebase) for the current user.
  bool _isLoading = true;
  
  //This shows a display value for user profile fields, returning 'Not provided' if the field is empty.
  String _displayValue(String value) {
    return value.trim().isEmpty ? 'Not provided' : value;
  }
  
  //This shows the display name for the user
  String _displayName(User user) {
    final fullName = '${user.firstName} ${user.lastName}'.trim();
    return fullName.isEmpty ? user.username : fullName;
  }

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }
  
  //This shows the user profile by loading the user data and login type from the UserService
  Future<void> _loadUserProfile() async {
    try {
      final loginType = await _userService.getLoginType();
      final userData = await _userService.getUserData();
      final fetchedUser = User.fromJson(userData);

      if (!mounted) return;

      setState(() {
        _user = fetchedUser;
        _loginType = loginType;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile: $e')),
      );
    }
  }
  
  //This updates the username by showing a dialog to input a new username, then calls the UserService to update it and reloads the profile.
  Future<void> _updateUsername() async {
    var usernameValue = _user?.username ?? '';

    final username = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Update username'),
          content: TextFormField(
            initialValue: usernameValue,
            autofocus: true,
            onChanged: (value) => usernameValue = value,
            decoration: const InputDecoration(labelText: 'Username'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(usernameValue.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (username == null || username.isEmpty) return;

    try {
      await _userService.updateUsername(username: username);
      await _loadUserProfile();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username updated successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update username: $e')),
      );
    }
  }

  // This shows a dialog to change the user's password and updates it via the UserService
  Future<void> _changePassword() async {
    final currentController = TextEditingController();
    final newController = TextEditingController();

    final password = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current password'),
            ),
            TextField(
              controller: newController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, 'change'),
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (password == null ||
        currentController.text.isEmpty ||
        newController.text.isEmpty) {
      currentController.dispose();
      newController.dispose();
      return;
    }

    if (newController.text.length < 6) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('New password must be at least 6 characters.'),
          ),
        );
      }
    } else {
      try {
        await _userService.resetPasswordFromCurrentPassword(
          currentPassword: currentController.text,
          newPassword: newController.text,
          email: _user?.email ?? '',
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Password updated successfully.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to change password: $e')),
          );
        }
      }
    }

    currentController.dispose();
    newController.dispose();
  }
  
  //This deletes the user's account after confirming the action and re-authenticating with the current password.
  Future<void> _deleteAccount() async {
    final passwordController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete account?'),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Current password'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && passwordController.text.isNotEmpty) {
      try {
        await _userService.deleteAccount(
          email: _user?.email ?? '',
          password: passwordController.text,
        );

        await _userService.logout();

        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/signin',
            (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete account: $e')),
          );
        }
      }
    }

    passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          _user != null && _user!.firstName.isNotEmpty
              ? _user!.firstName
              : 'Profile',
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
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
                              color: Colors.black.withValues(
                                alpha: isDarkMode ? 0.2 : 0.05,
                              ),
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
                              backgroundColor: Colors.grey[300],
                              backgroundImage: (_user!.image.isNotEmpty && _loginType == LoginType.dummyJson)
                                  ? NetworkImage(_user!.image)
                                  : null,
                              child: (_user!.image.isEmpty || _loginType == LoginType.firebase)
                                  ? const Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Colors.grey,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _displayName(_user!),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '@${_user!.username}',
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
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDarkMode ? 0.2 : 0.05,
                              ),
                              spreadRadius: 2,
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.person_outline, color: Colors.amber),
                              title: Text('First Name', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
                              trailing: Text(_displayValue(_user!.firstName), style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey)),
                            ),
                            Divider(height: 1, indent: 16, endIndent: 16, color: isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                            ListTile(
                              leading: const Icon(Icons.person_outline, color: Colors.amber),
                              title: Text('Last Name', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
                              trailing: Text(_displayValue(_user!.lastName), style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey)),
                            ),
                            if (_loginType == LoginType.firebase) ...[
                              Divider(height: 1, indent: 16, endIndent: 16, color: isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                              ListTile(
                                leading: const Icon(Icons.email_outlined, color: Colors.amber),
                                title: Text('Email Address', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
                                trailing: Text(_displayValue(_user!.email), style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey)),
                              ),
                              Divider(height: 1, indent: 16, endIndent: 16, color: isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                              ListTile(
                                leading: const Icon(Icons.cake_outlined, color: Colors.amber),
                                title: Text('Age', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
                                trailing: Text(_user!.age == 0 ? 'Not provided' : '${_user!.age}', style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey)),
                              ),
                              Divider(height: 1, indent: 16, endIndent: 16, color: isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                              ListTile(
                                leading: const Icon(Icons.phone_outlined, color: Colors.amber),
                                title: Text('Contact Number', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
                                trailing: Text(_displayValue(_user!.contactNo), style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey)),
                              ),
                            ],
                            Divider(height: 1, indent: 16, endIndent: 16, color: isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                            ListTile(
                              leading: const Icon(Icons.badge_outlined, color: Colors.amber),
                              title: Text('User ID', style: TextStyle(color: isDarkMode ? Colors.white : Colors.black87)),
                              trailing: Text(_displayValue('#${_user!.id}'), style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (_loginType == LoginType.firebase) ...[
                        ListTile(
                          leading: const Icon(Icons.edit),
                          title: const Text('Update username'),
                          onTap: _updateUsername,
                        ),
                        ListTile(
                          leading: const Icon(Icons.lock_outline),
                          title: const Text('Change password'),
                          onTap: _changePassword,
                        ),
                        ListTile(
                          leading: const Icon(Icons.delete_outline),
                          title: const Text('Delete account'),
                          onTap: _deleteAccount,
                        ),
                      ],
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
    );
  }
}