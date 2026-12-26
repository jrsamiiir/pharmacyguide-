
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

bool supabaseReady = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  if (supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty) {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseKey,
    );
    supabaseReady = true;
  }

  runApp(const PharmaGuideApp());
}

class PharmaGuideApp extends StatelessWidget {
  const PharmaGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PharmaGuide Egypt',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1769AA),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F8FC),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  final searchController = TextEditingController();

  bool isLoading = false;
  String? searchError;
  List<Map<String, dynamic>> medicines = [];

  final sections = const [
    ('الأدوية', Icons.medication_outlined),
    ('المثائل والبدائل', Icons.compare_arrows),
    ('التداخلات', Icons.health_and_safety_outlined),
    ('حساب الجرعات', Icons.calculate_outlined),
    ('تحليل الروشتة', Icons.document_scanner_outlined),
    ('المساعد الذكي', Icons.psychology_outlined),
    ('التحديثات', Icons.notifications_active_outlined),
    ('التعليم الطبي', Icons.school_outlined),
  ];

  Future<void> _searchMedicines(String value) async {
    final query = value.trim();

    if (query.isEmpty) return;

    if (!supabaseReady) {
      setState(() {
        searchError = 'قاعدة البيانات غير متصلة. راجع إعدادات Supabase.';
        medicines = [];
      });
      return;
    }

    setState(() {
      isLoading = true;
      searchError = null;
      medicines = [];
    });

    try {
      final result = await Supabase.instance.client
          .from('medicines')
          .select(
            'id, brand_name, brand_name_ar, strength_text, dosage_form',
          )
          .eq('is_published', true)
          .or(
            'brand_name.ilike.%$query%,brand_name_ar.ilike.%$query%',
          )
          .limit(30);

      if (!mounted) return;

      setState(() {
        medicines = List<Map<String, dynamic>>.from(result);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        searchError = 'حدث خطأ أثناء البحث. راجع اتصال قاعدة البيانات.';
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PharmaGuide Egypt',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              'مرجعك الطبي والدوائي الذكي',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF103B63),
                    Color(0xFF1976B9),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أهلاً بك في PharmaGuide',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'ابحث، قارن، وراجع المعلومات الدوائية من مصادر موثوقة.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: searchController,
              textDirection: TextDirection.rtl,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'ابحث باسم الدواء أو المادة الفعالة...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () =>
                      _searchMedicines(searchController.text),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: _searchMedicines,
            ),
            const SizedBox(height: 12),

            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),

            if (searchError != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  searchError!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            if (!isLoading &&
                searchError == null &&
                searchController.text.trim().isNotEmpty &&
                medicines.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('لا توجد نتائج منشورة لهذا البحث.'),
              ),

            ...medicines.map((medicine) {
              final name =
                  medicine['brand_name_ar']?.toString().isNotEmpty == true
                      ? medicine['brand_name_ar'].toString()
                      : medicine['brand_name']?.toString() ?? 'دواء';

              return Card(
                elevation: 0,
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.medication_outlined),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text([
                    medicine['brand_name'] ?? '',
                    medicine['strength_text'] ?? '',
                    medicine['dosage_form'] ?? '',
                  ].where((e) => e.toString().isNotEmpty).join(' • ')),
                ),
              );
            }),

            const SizedBox(height: 22),
            const Text(
              'الأدوات والأقسام',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sections.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.8,
              ),
              itemBuilder: (context, index) {
                final section = sections[index];

                return Card(
                  elevation: 0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => selectedIndex = index),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(
                            section.$2,
                            color: Theme.of(context).colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              section.$1,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 0,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: Color(0xFF16845B),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'الدقة والمراجعة العلمية',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'تعرض المعلومات الدوائية المنشورة فقط. '
                      'يجب مراجعة المصادر والمعلومات قبل الاعتماد السريري.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex.clamp(0, 2).toInt(),
        onDestinationSelected: (value) =>
            setState(() => selectedIndex = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'البحث',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
