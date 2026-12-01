import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LamsetFanApp());
}

// =====================================================
// الهوية البصرية - لمسة فن
// =====================================================

const cream = Color(0xFFF7F3EB);
const beige = Color(0xFFE8DDCC);
const gold = Color(0xFFB69A65);
const charcoal = Color(0xFF252525);
const olive = Color(0xFF72745B);
const whatsappGreen = Color(0xFF258D55);

const adminPassword = '123456';

const List<String> defaultCategories = [
  'غرف النوم',
  'الدواليب',
  'الطاولات',
  'التسريحات',
  'الديكورات',
  'كوش المناسبات',
  'الحديد والخشب',
];

// =====================================================
// أيقونات الأقسام
// =====================================================

IconData categoryIcon(String category) {
  switch (category) {
    case 'غرف النوم':
      return Icons.bed_outlined;
    case 'الدواليب':
      return Icons.door_sliding_outlined;
    case 'الطاولات':
      return Icons.table_restaurant_outlined;
    case 'التسريحات':
      return Icons.desk_outlined;
    case 'الديكورات':
      return Icons.chair_outlined;
    case 'كوش المناسبات':
      return Icons.local_florist_outlined;
    case 'الحديد والخشب':
      return Icons.handyman_outlined;
    default:
      return Icons.category_outlined;
  }
}

// =====================================================
// نموذج المنتج
// =====================================================

class Product {
  String name;
  String description;
  String category;
  String? imagePath;

  Product({
    required this.name,
    required this.description,
    required this.category,
    this.imagePath,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'imagePath': imagePath,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'غير مصنف',
      imagePath: json['imagePath']?.toString(),
    );
  }
}

// =====================================================
// التطبيق
// =====================================================

class LamsetFanApp extends StatelessWidget {
  const LamsetFanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'لمسة فن',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        fontFamily: 'Cairo',
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          surface: cream,
        ),
      ),
      home: const HomePage(),
    );
  }
}

// =====================================================
// الصفحة الرئيسية
// =====================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;

  String selectedCategory = 'الكل';

  bool loading = true;
  bool isAdmin = false;

  List<Product> products = [];

  List<String> categories = [];

  // ===================================================
  // البداية
  // ===================================================

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    await loadCategories();
    await loadProducts();

    if (mounted) {
      setState(() => loading = false);
    }
  }

  // ===================================================
  // تحميل الأقسام
  // ===================================================

  Future<void> loadCategories() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getStringList('lamset_fan_categories');

    categories = saved ?? List<String>.from(defaultCategories);

    if (saved == null) {
      await saveCategories();
    }
  }

  Future<void> saveCategories() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'lamset_fan_categories',
      categories,
    );
  }

  // ===================================================
  // تحميل المنتجات
  // ===================================================

  Future<void> loadProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final saved = prefs.getString('lamset_fan_products');

      if (saved != null) {
        final List data = jsonDecode(saved);

        products = data
            .map(
              (e) => Product.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList();
      } else {
        products = [
          Product(
            name: 'غرف نوم عصرية',
            description: 'تصاميم أنيقة تناسب منزلك',
            category: 'غرف النوم',
          ),
          Product(
            name: 'دواليب مودرن',
            description: 'دواليب بتصاميم عملية وجميلة',
            category: 'الدواليب',
          ),
          Product(
            name: 'طاولات استقبال',
            description: 'أناقة في كل التفاصيل',
            category: 'الطاولات',
          ),
          Product(
            name: 'تسريحات أنيقة',
            description: 'تصاميم مميزة لمنزلك',
            category: 'التسريحات',
          ),
        ];

        await saveProducts();
      }
    } catch (e) {
      products = [];
    }
  }

  // ===================================================
  // حفظ المنتجات
  // ===================================================

  Future<void> saveProducts() async {
    final prefs = await SharedPreferences.getInstance();

    final data = products.map((p) => p.toJson()).toList();

    await prefs.setString(
      'lamset_fan_products',
      jsonEncode(data),
    );
  }

  // ===================================================
  // حفظ الصور داخل ملفات التطبيق
  // ===================================================

  Future<String> saveImagePermanently(String source) async {
    final directory = await getApplicationDocumentsDirectory();

    final extension = source.contains('.')
        ? source.split('.').last
        : 'jpg';

    final destination =
        '${directory.path}/product_${DateTime.now().microsecondsSinceEpoch}.$extension";

    final file = await File(source).copy(destination);

    return file.path;
  }

  // ===================================================
  // الرسائل
  // ===================================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
        ),
        backgroundColor: charcoal,
      ),
    );
  }

  // ===================================================
  // تسجيل دخول المدير
  // ===================================================

  Future<void> openAdminLogin() async {
    final controller = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: cream,
            title: const Text('مدير التطبيق'),
            content: TextField(
              controller: controller,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'كلمة المرور',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(
                    dialogContext,
                    controller.text == adminPassword,
                  );
                },
                child: const Text('دخول'),
              ),
            ],
          ),
        );
      },
    );

    controller.dispose();

    if (!mounted) return;

    if (result == true) {
      setState(() {
        isAdmin = true;
        selectedTab = 1;
      });

      showMessage('مرحباً بك في لوحة إدارة لمسة فن');
    } else if (result == false) {
      showMessage('كلمة المرور غير صحيحة');
    }
  }

  void adminLogout() {
    setState(() {
      isAdmin = false;
      selectedTab = 2;
    });

    showMessage('تم تسجيل الخروج');
  }

  // ===================================================
  // إدارة الأقسام
  // ===================================================

  Future<void> manageCategories() async {
    if (!isAdmin) return;

    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, refreshDialog) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                backgroundColor: cream,
                title: const Text('إدارة الأقسام'),
                content: SizedBox(
                  width: 400,
                  height: 400,
                  child: Column(
                    children: [
                      TextField(
                        controller: controller,
                        decoration: InputDecoration(
                          hintText: 'اسم القسم الجديد',
                          prefixIcon: const Icon(Icons.category),
                          suffixIcon: IconButton(
                            icon: const Icon(
                              Icons.add_circle,
                              color: gold,
                            ),
                            onPressed: () async {
                              final name = controller.text.trim();

                              if (name.isEmpty) {
                                showMessage('اكتب اسم القسم');
                                return;
                              }

                              if (categories.contains(name)) {
                                showMessage('هذا القسم موجود بالفعل');
                                return;
                              }

                              setState(() {
                                categories.add(name);
                              });

                              await saveCategories();

                              controller.clear();
                              refreshDialog(() {});
                            },
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: categories.length,
                          itemBuilder: (_, index) {
                            final category = categories[index];

                            return ListTile(
                              leading: Icon(
                                categoryIcon(category),
                                color: gold,
                              ),
                              title: Text(category),
                              trailing: PopupMenuButton<String>(
                                onSelected: (action) async {
                                  if (action == 'edit') {
                                    await editCategory(category);
                                    refreshDialog(() {});
                                  }

                                  if (action == 'delete') {
                                    await deleteCategory(category);
                                    refreshDialog(() {});
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('تعديل الاسم'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('حذف القسم'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('إغلاق'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    controller.dispose();
  }

  // ===================================================
  // تعديل القسم
  // ===================================================

  Future<void> editCategory(String oldName) async {
    final controller = TextEditingController(text: oldName);

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: cream,
            title: const Text('تعديل القسم'),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'اسم القسم',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                    dialogContext,
                    controller.text.trim(),
                  );
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );

    controller.dispose();

    if (newName == null || newName.trim().isEmpty) return;

    if (categories.contains(newName) && newName != oldName) {
      showMessage('اسم القسم موجود بالفعل');
      return;
    }

    setState(() {
      final index = categories.indexOf(oldName);

      if (index != -1) {
        categories[index] = newName;
      }

      for (final product in products) {
        if (product.category == oldName) {
          product.category = newName;
        }
      }

      if (selectedCategory == oldName) {
        selectedCategory = newName;
      }
    });

    await saveCategories();
    await saveProducts();

    showMessage('تم تعديل القسم');
  }

  // ===================================================
  // حذف القسم
  // ===================================================

  Future<void> deleteCategory(String category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: cream,
            title: const Text('حذف القسم'),
            content: Text(
              'هل تريد حذف قسم "$category"؟\n'
              'المنتجات لن تُحذف، وسيتم نقلها إلى قسم غير مصنف.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('حذف'),
              ),
            ],
          ),
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      categories.remove(category);

      if (products.any((p) => p.category == category)) {
        if (!categories.contains('غير مصنف')) {
          categories.add('غير مصنف');
        }

        for (final product in products) {
          if (product.category == category) {
            product.category = 'غير مصنف';
          }
        }
      }

      if (selectedCategory == category) {
        selectedCategory = 'الكل';
      }
    });

    await saveCategories();
    await saveProducts();

    showMessage('تم حذف القسم');
  }

  // ===================================================
  // إضافة / تعديل منتج
  // ===================================================

  Future<void> editProduct({Product? oldProduct}) async {
    if (!isAdmin) return;

    if (categories.isEmpty) {
      showMessage('أضف قسمًا أولاً');
      return;
    }

    final result = await showDialog<Product>(
      context: context,
      builder: (_) => ProductFormDialog(
        product: oldProduct,
        categories: categories,
      ),
    );

    if (result == null) return;

    try {
      if (result.imagePath != null &&
          result.imagePath != oldProduct?.imagePath) {
        result.imagePath =
            await saveImagePermanently(result.imagePath!);
      }

      setState(() {
        if (oldProduct == null) {
          products.add(result);
        } else {
          final index = products.indexOf(oldProduct);

          if (index != -1) {
            products[index] = result;
          }
        }
      });

      await saveProducts();

      showMessage('تم حفظ المنتج بنجاح');
    } catch (e) {
      showMessage('تعذر حفظ المنتج');
    }
  }

  // ===================================================
  // حذف المنتج
  // ===================================================

  Future<void> deleteProduct(Product product) async {
    if (!isAdmin) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: cream,
            title: const Text('حذف المنتج'),
            content: Text('هل تريد حذف ${product.name}؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text(
                  'حذف',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (confirm == true) {
      setState(() => products.remove(product));

      await saveProducts();

      showMessage('تم حذف المنتج');
    }
  }

  // ===================================================
  // واتساب
  // ===================================================

  Future<void> openWhatsApp({String? productName}) async {
    final message = productName == null
        ? 'مرحباً، أريد الاستفسار عن منتجات لمسة فن'
        : 'مرحباً، أريد الاستفسار عن المنتج: $productName';

    final uri = Uri.parse(
      'https://wa.me/967730772670?text=${Uri.encodeComponent(message)}',
    );

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        showMessage('تعذر فتح واتساب');
      }
    } catch (e) {
      showMessage('تعذر فتح واتساب');
    }
  }

  Future<void> openLink(String link) async {
    try {
      final opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );

      if (!opened) showMessage('تعذر فتح الرابط');
    } catch (e) {
      showMessage('تعذر فتح الرابط');
    }
  }

  // ===================================================
  // عرض الصورة المكبرة
  // ===================================================

  void openZoomImage(Product product) {
    if (product.imagePath == null ||
        !File(product.imagePath!).existsSync()) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ZoomImagePage(
          imagePath: product.imagePath!,
          productName: product.name,
          onWhatsApp: () => openWhatsApp(
            productName: product.name,
          ),
        ),
      ),
    );
  }

  // ===================================================
  // المنتجات المعروضة
  // ===================================================

  List<Product> get visibleProducts {
    if (selectedCategory == 'الكل') {
      return products;
    }

    return products
        .where((p) => p.category == selectedCategory)
        .toList();
  }

  // ===================================================
  // واجهة التطبيق
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: cream,
          elevation: 0,
          title: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: gold,
                    width: 1.5,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'LE',
                    style: TextStyle(
                      color: gold,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'لمسة فن',
                    style: TextStyle(
                      color: charcoal,
                      fontWeight: FontWeight.bold,
                      fontSize: 21,
                    ),
                  ),
                  Text(
                    'للحديد والخشب والديكورات',
                    style: TextStyle(
                      color: olive,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: loading
            ? const Center(
                child: CircularProgressIndicator(color: gold),
              )
            : IndexedStack(
                index: selectedTab,
                children: [
                  buildHome(),
                  buildProducts(),
                  buildContact(),
                ],
              ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: whatsappGreen,
          foregroundColor: Colors.white,
          onPressed: () => openWhatsApp(),
          child: const Icon(Icons.chat, size: 28),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: beige,
          selectedIndex: selectedTab,
          onDestinationSelected: (index) {
            setState(() => selectedTab = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: gold),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view, color: gold),
              label: 'المنتجات',
            ),
            NavigationDestination(
              icon: Icon(Icons.contact_page_outlined),
              selectedIcon: Icon(Icons.contact_page, color: gold),
              label: 'تواصل معنا',
            ),
          ],
        ),
      ),
    );
  }

  // ===================================================
  // الصفحة الرئيسية
  // ===================================================

  Widget buildHome() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF34332E),
                Color(0xFF20201D),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'لمسة فن',
                style: TextStyle(
                  color: Color(0xFFD5BD8B),
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'نصنع الجمال.. ونصمم التفاصيل',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () {
                  setState(() => selectedTab = 1);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: gold),
                ),
                child: const Text('اكتشف منتجاتنا'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        sectionTitle('أقسام المنتجات'),
        const SizedBox(height: 13),
        SizedBox(
          height: 105,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              categoryCard('الكل', Icons.grid_view_rounded),
              ...categories.map(
                (c) => categoryCard(c, categoryIcon(c)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        sectionTitle('منتجاتنا المميزة'),
        const SizedBox(height: 13),
        productGrid(products.take(4).toList()),
        const SizedBox(height: 22),
        contactBanner(),
      ],
    );
  }

  // ===================================================
  // بطاقات الأقسام
  // ===================================================

  Widget categoryCard(String name, IconData icon) {
    final active = selectedCategory == name;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = name;
          selectedTab = 1;
        });
      },
      child: Container(
        width: 88,
        margin: const EdgeInsets.only(left: 10),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: active ? beige : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? gold : const Color(0xFFE7E1D8),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: olive, size: 29),
            const SizedBox(height: 7),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================================================
  // صفحة المنتجات
  // ===================================================

  Widget buildProducts() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: sectionTitle(
                isAdmin ? 'إدارة المنتجات' : 'معرض منتجات لمسة فن',
              ),
            ),
            if (isAdmin)
              IconButton(
                tooltip: 'إدارة الأقسام',
                onPressed: manageCategories,
                icon: const Icon(
                  Icons.category_outlined,
                  color: olive,
                  size: 30,
                ),
              ),
            if (isAdmin)
              IconButton(
                tooltip: 'إضافة منتج',
                onPressed: () => editProduct(),
                icon: const Icon(
                  Icons.add_circle,
                  color: gold,
                  size: 35,
                ),
              ),
          ],
        ),
        if (isAdmin)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'يمكنك إضافة أقسام ومنتجات وتعديلها وحذفها',
              style: TextStyle(
                color: olive,
                fontSize: 12,
              ),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('الكل'),
              selected: selectedCategory == 'الكل',
              selectedColor: beige,
              onSelected: (_) {
                setState(() => selectedCategory = 'الكل');
              },
            ),
            ...categories.map(
              (c) => ChoiceChip(
                label: Text(c),
                selected: selectedCategory == c,
                selectedColor: beige,
                onSelected: (_) {
                  setState(() => selectedCategory = c);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (visibleProducts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(35),
            child: Center(
              child: Text(
                'لا توجد منتجات في هذا القسم حالياً',
                style: TextStyle(color: olive),
              ),
            ),
          )
        else
          productGrid(visibleProducts),
      ],
    );
  }

  // ===================================================
  // شبكة المنتجات
  // ===================================================

  Widget productGrid(List<Product> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.66,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        final product = items[index];

        return GestureDetector(
          onTap: () => showProductDetails(product),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: const Color(0xFFE8E0D4),
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(7),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: cream,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        product.imagePath != null &&
                                File(product.imagePath!).existsSync()
                            ? Image.file(
                                File(product.imagePath!),
                                fit: BoxFit.cover,
                              )
                            : Icon(
                                categoryIcon(product.category),
                                size: 65,
                                color: gold,
                              ),

                        // علامة التواصل وسط الصورة
                        if (!isAdmin)
                          Center(
                            child: GestureDetector(
                              onTap: () {
                                openWhatsApp(
                                  productName: product.name,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.45),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.65),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.chat,
                                  color: whatsappGreen,
                                  size: 25,
                                ),
                              ),
                            ),
                          ),

                        // العلامة المائية
                        Positioned(
                          bottom: 5,
                          right: 5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.35),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'LE | لمسة فن',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 8,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    product.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    product.description.isEmpty
                        ? product.category
                        : product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      color: olive,
                    ),
                  ),
                ),
                if (isAdmin)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () => editProduct(
                          oldProduct: product,
                        ),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: olive,
                          size: 21,
                        ),
                      ),
                      IconButton(
                        onPressed: () => deleteProduct(product),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ===================================================
  // تفاصيل المنتج
  // ===================================================

  void showProductDetails(Product product) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: cream,
            contentPadding: const EdgeInsets.all(15),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (product.imagePath != null &&
                      File(product.imagePath!).existsSync())
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(dialogContext);
                        openZoomImage(product);
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.file(
                              File(product.imagePath!),
                              height: 240,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.45),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.zoom_in,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: beige,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        categoryIcon(product.category),
                        size: 80,
                        color: gold,
                      ),
                    ),
                  const SizedBox(height: 15),
                  Text(
                    product.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: charcoal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product.description,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product.category,
                    style: const TextStyle(color: olive),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        openWhatsApp(productName: product.name);
                      },
                      icon: const Icon(Icons.chat),
                      label: const Text('اطلب عبر واتساب'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: whatsappGreen,
                        foregroundColor: Colors.white,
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

  // ===================================================
  // صفحة التواصل
  // ===================================================

  Widget buildContact() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const Icon(
          Icons.diamond_outlined,
          color: gold,
          size: 65,
        ),
        const SizedBox(height: 12),
        const Text(
          'تواصل مع لمسة فن',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: charcoal,
          ),
        ),
        const SizedBox(height: 25),
        contactTile(
          Icons.phone,
          'واتساب / اتصال',
          '967730772670',
          () => openWhatsApp(),
        ),
        contactTile(
          Icons.camera_alt_outlined,
          'Instagram',
          'Lamst_fn77',
          () => openLink(
            'https://www.instagram.com/Lamst_fn77/',
          ),
        ),
        contactTile(
          Icons.facebook,
          'Facebook',
          'لمسة فن',
          () => openLink(
            'https://www.facebook.com/',
          ),
        ),
        contactTile(
          Icons.location_on_outlined,
          'موقعنا',
          'تعز - الحوبان - شارع البريد',
          null,
        ),
        const SizedBox(height: 25),
        Card(
          color: beige,
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: const Icon(
              Icons.admin_panel_settings,
              color: gold,
              size: 34,
            ),
            title: const Text(
              'مدير التطبيق',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              isAdmin
                  ? 'أنت مسجل الدخول كمدير'
                  : 'بوابة خاصة بإدارة المنتجات والأقسام',
            ),
            trailing: Icon(
              isAdmin ? Icons.logout : Icons.lock_outline,
              color: gold,
            ),
            onTap: () {
              if (isAdmin) {
                adminLogout();
              } else {
                openAdminLogin();
              }
            },
          ),
        ),
        const SizedBox(height: 25),
        contactBanner(),
      ],
    );
  }

  // ===================================================
  // بطاقة التواصل
  // ===================================================

  Widget contactTile(
    IconData icon,
    String title,
    String value,
    VoidCallback? action,
  ) {
    return Card(
      color: Colors.white,
      child: ListTile(
        onTap: action,
        leading: Icon(icon, color: gold, size: 28),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(value),
        trailing: const Icon(
          Icons.arrow_back_ios_new,
          size: 15,
        ),
      ),
    );
  }

  // ===================================================
  // العناوين
  // ===================================================

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        color: charcoal,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // ===================================================
  // بطاقة لمسة فن
  // ===================================================

  Widget contactBanner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: beige,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Text(
            'لمسة فن',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: charcoal,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'للحديد والخشب والديكورات',
            style: TextStyle(color: olive),
          ),
          SizedBox(height: 8),
          Text(
            'تعز - الحوبان - شارع البريد',
            style: TextStyle(
              fontSize: 12,
              color: charcoal,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// نموذج إضافة وتعديل المنتجات
// =====================================================

class ProductFormDialog extends StatefulWidget {
  final Product? product;
  final List<String> categories;

  const ProductFormDialog({
    super.key,
    this.product,
    required this.categories,
  });

  @override
  State<ProductFormDialog> createState() =>
      _ProductFormDialogState();
}

class _ProductFormDialogState
    extends State<ProductFormDialog> {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final ImagePicker picker = ImagePicker();

  String selectedCategory = '';
  String? imagePath;

  @override
  void initState() {
    super.initState();

    if (widget.categories.isNotEmpty) {
      selectedCategory = widget.categories.first;
    }

    if (widget.product != null) {
      nameController.text = widget.product!.name;
      descriptionController.text = widget.product!.description;

      if (widget.categories.contains(widget.product!.category)) {
        selectedCategory = widget.product!.category;
      }

      imagePath = widget.product!.imagePath;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // ===================================================
  // اختيار صورة المنتج
  // ===================================================

  Future<void> chooseImage() async {
    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image != null && mounted) {
        setState(() => imagePath = image.path);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر اختيار الصورة'),
        ),
      );
    }
  }

  // ===================================================
  // حفظ المنتج
  // ===================================================

  void save() {
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى كتابة اسم المنتج'),
        ),
      );
      return;
    }

    if (widget.categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إضافة قسم أولاً'),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      Product(
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        category: selectedCategory,
        imagePath: imagePath,
      ),
    );
  }

  // ===================================================
  // الواجهة
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: cream,
        title: Text(
          widget.product == null
              ? 'إضافة منتج جديد'
              : 'تعديل المنتج',
          style: const TextStyle(
            color: charcoal,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: chooseImage,
                child: Container(
                  width: 190,
                  height: 150,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: beige,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: gold),
                  ),
                  child: imagePath != null &&
                          File(imagePath!).existsSync()
                      ? Image.file(
                          File(imagePath!),
                          fit: BoxFit.cover,
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
 