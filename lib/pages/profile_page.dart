import 'package:flutter/material.dart';
import '../bindings/profile_binding.dart';
import '../models/user_model.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoading = true;
  UserModel? _user;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await ProfileBinding.controller.getCurrentUser();
    setState(() {
      _user = user;
      _isLoading = false;
      if (user == null) {
        _error = 'Data akun tidak ditemukan';
      }
    });
  }

  Future<void> _showEditUsernameDialog() async {
    if (_user == null) {
      return;
    }
    final textController = TextEditingController(text: _user!.username);
    String? errorText;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Ubah Username'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: textController,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      errorText: errorText,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final newUsername = textController.text.trim();
                    final result = await ProfileBinding.controller
                        .updateUsername(newUsername);
                    if (!mounted) {
                      return;
                    }
                    if (result != null) {
                      setStateDialog(() {
                        errorText = result;
                      });
                    } else {
                      setState(() {
                        _user = UserModel(
                          id: _user!.id,
                          username: newUsername,
                          email: _user!.email,
                        );
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showEditEmailDialog() async {
    if (_user == null) {
      return;
    }
    final textController = TextEditingController(text: _user!.email);
    String? errorText;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Ubah Email'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: textController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      errorText: errorText,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final newEmail = textController.text.trim();
                    final result = await ProfileBinding.controller.updateEmail(
                      newEmail,
                    );
                    if (!mounted) {
                      return;
                    }
                    if (result != null) {
                      setStateDialog(() {
                        errorText = result;
                      });
                    } else {
                      setState(() {
                        _user = UserModel(
                          id: _user!.id,
                          username: _user!.username,
                          email: newEmail,
                        );
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showEditPasswordDialog() async {
    if (_user == null) {
      return;
    }
    final textController = TextEditingController();
    String? errorText;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Ubah Password'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: textController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password baru',
                      errorText: errorText,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final newPassword = textController.text;
                    final result = await ProfileBinding.controller
                        .updatePassword(newPassword);
                    if (!mounted) {
                      return;
                    }
                    if (result != null) {
                      setStateDialog(() {
                        errorText = result;
                      });
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _handleLogout() async {
    await ProfileBinding.controller.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: const Color(0xFF8B0000),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Akun',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.home),
                    color: Colors.white,
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/root');
                    },
                  ),
                ],
              ),
            ),
            if (_isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_user == null)
              Expanded(
                child: Center(
                  child: Text(
                    _error ?? 'Data akun tidak ditemukan',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    top: 24,
                    left: 20,
                    right: 20,
                    bottom: 20,
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person,
                          size: 44,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _user!.username,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _user!.email,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(
                                Icons.person,
                                color: Color(0xFF8B0000),
                              ),
                              title: const Text('Username'),
                              subtitle: Text(_user!.username),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit),
                                color: Colors.grey.shade700,
                                onPressed: _showEditUsernameDialog,
                              ),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.email,
                                color: Color(0xFF8B0000),
                              ),
                              title: const Text('Email'),
                              subtitle: Text(_user!.email),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit),
                                color: Colors.grey.shade700,
                                onPressed: _showEditEmailDialog,
                              ),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.lock,
                                color: Color(0xFF8B0000),
                              ),
                              title: const Text('Password'),
                              subtitle: const Text('********'),
                              trailing: TextButton(
                                onPressed: _showEditPasswordDialog,
                                child: const Text('Ubah Password'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _handleLogout,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text(
                                    'Logout',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Column(
                        children: [
                          ListTile(
                            tileColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            leading: const Icon(
                              Icons.store,
                              color: Color(0xFF8B0000),
                            ),
                            title: const Text('Info Warung'),
                            subtitle: const Text('Jam buka: 10:00 - 22:00'),
                            onTap: () {},
                          ),
                          const SizedBox(height: 10),
                          ListTile(
                            tileColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            leading: const Icon(
                              Icons.phone,
                              color: Color(0xFF8B0000),
                            ),
                            title: const Text('Hubungi'),
                            subtitle: const Text('+62 812-3456-7890'),
                            onTap: () {},
                          ),
                        ],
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
