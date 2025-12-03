import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/admin_controller.dart';
import '../models/admin_model.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late final AdminController controller;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  Uint8List? _pickedImageBytes;
  String? _pickedImageName;
  String? _imageError;

  bool _isSaving = false;
  AdminFood? _editingFood;

  @override
  void initState() {
    super.initState();
    controller = Get.put(AdminController());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(BuildContext sheetContext) async {
    final XFile? picked =
    await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) {
      return;
    }

    final bytes = await picked.readAsBytes();
    if (bytes.lengthInBytes > 3 * 1024 * 1024) {
      setState(() {
        _imageError = 'Ukuran gambar maksimal 3MB';
        _pickedImageBytes = null;
        _pickedImageName = null;
      });
      ScaffoldMessenger.of(sheetContext).showSnackBar(
        const SnackBar(
          content: Text('Ukuran gambar maksimal 3MB'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _imageError = null;
      _pickedImageBytes = bytes;
      _pickedImageName = picked.name;
    });
  }

  void _openFoodForm({AdminFood? food}) {
    _editingFood = food;
    _imageError = null;

    if (food != null) {
      _nameController.text = food.name;
      _priceController.text = food.price.replaceAll(RegExp(r'[^0-9]'), '');
      _categoryController.text = food.category;
      _descriptionController.text = food.description ?? '';
      _pickedImageBytes = null;
      _pickedImageName = null;
    } else {
      _nameController.clear();
      _priceController.clear();
      _categoryController.clear();
      _descriptionController.clear();
      _pickedImageBytes = null;
      _pickedImageName = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: bottomInset + 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _editingFood == null ? 'Tambah Menu' : 'Edit Menu',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B0000),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Menu',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga (contoh: 28000)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Harga wajib diisi';
                      }
                      if (!RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
                        return 'Masukkan angka saja';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Kategori (makanan/minuman)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Kategori wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Gambar Menu',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _pickedImageBytes != null
                              ? Image.memory(
                            _pickedImageBytes!,
                            fit: BoxFit.cover,
                          )
                              : (_editingFood != null &&
                              _editingFood!.imageUrl.isNotEmpty
                              ? Image.network(
                            _editingFood!.imageUrl,
                            fit: BoxFit.cover,
                          )
                              : const Icon(
                            Icons.fastfood,
                            color: Colors.grey,
                          )),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(sheetContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFF8B0000),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.image_rounded,
                              color: Color(0xFF8B0000),
                            ),
                            label: const Text(
                              'Pilih dari Galeri',
                              style: TextStyle(
                                color: Color(0xFF8B0000),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_imageError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _imageError!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving
                          ? null
                          : () async {
                        if (!_formKey.currentState!.validate()) {
                          return;
                        }
                        setState(() {
                          _isSaving = true;
                        });

                        final String? errorMessage =
                        _editingFood == null
                            ? await controller.createFood(
                          name:
                          _nameController.text.trim(),
                          price:
                          _priceController.text.trim(),
                          category: _categoryController.text
                              .trim(),
                          description:
                          _descriptionController.text
                              .trim()
                              .isEmpty
                              ? null
                              : _descriptionController.text
                              .trim(),
                          imageBytes: _pickedImageBytes,
                          imageFileName: _pickedImageName,
                        )
                            : await controller.updateFood(
                          id: _editingFood!.id,
                          name:
                          _nameController.text.trim(),
                          price:
                          _priceController.text.trim(),
                          category: _categoryController.text
                              .trim(),
                          description:
                          _descriptionController.text
                              .trim()
                              .isEmpty
                              ? null
                              : _descriptionController.text
                              .trim(),
                          newImageBytes: _pickedImageBytes,
                          newImageFileName:
                          _pickedImageName,
                        );

                        setState(() {
                          _isSaving = false;
                        });

                        if (!mounted) return;

                        if (errorMessage == null) {
                          Navigator.of(sheetContext).pop();

                          final isCreate =
                              _editingFood == null;
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            SnackBar(
                              content: Text(
                                isCreate
                                    ? 'Menu berhasil ditambahkan'
                                    : 'Menu berhasil diperbarui',
                              ),
                              backgroundColor: Colors.green,
                              behavior:
                              SnackBarBehavior.floating,
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            SnackBar(
                              content: Text(errorMessage),
                              backgroundColor: Colors.redAccent,
                              behavior:
                              SnackBarBehavior.floating,
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B0000),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _editingFood == null
                                ? 'Simpan Menu'
                                : 'Update Menu',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (_isSaving) ...[
                            const SizedBox(width: 8),
                            const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(AdminFood food) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Menu'),
          content: Text(
            'Yakin ingin menghapus "${food.name}" dari daftar menu?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                final success =
                await controller.deleteFood(food.id);
                if (mounted) {
                  Navigator.of(dialogContext).pop();
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Menu berhasil dihapus'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                        margin: EdgeInsets.all(16),
                      ),
                    );
                  } else {
                    final msg =
                        controller.errorMessage.value ??
                            'Gagal menghapus menu';
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(msg),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.all(16),
                      ),
                    );
                  }
                }
              },
              child: const Text(
                'Hapus',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showLogoutDialog() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari Admin'),
          content: const Text(
            'Anda yakin ingin logout dari akun admin?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      AdminController.isAdminLoggedIn = false;
      if (mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Admin'),
          backgroundColor: const Color(0xFF8B0000),
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text(
            'Anda tidak memiliki akses admin.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.redAccent,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _showLogoutDialog,
        ),
        title: const Text('Kelola Menu'),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openFoodForm(),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.errorMessage.value != null &&
            controller.foods.isEmpty) {
          return Center(
            child: Text(
              controller.errorMessage.value!,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (controller.foods.isEmpty) {
          return const Center(
            child: Text('Belum ada menu. Tambahkan menu baru.'),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.foods.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final food = controller.foods[index];
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 3,
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: food.imageUrl.isNotEmpty
                      ? Image.network(
                    food.imageUrl,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  )
                      : Container(
                    width: 56,
                    height: 56,
                    color: const Color(0xFFF5F5F5),
                    child: const Icon(
                      Icons.fastfood,
                      color: Colors.grey,
                    ),
                  ),
                ),
                title: Text(
                  food.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${food.price} • ${food.category}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Color(0xFF8B0000),
                      ),
                      onPressed: () => _openFoodForm(food: food),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      onPressed: () => _confirmDelete(food),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
