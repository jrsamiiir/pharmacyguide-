

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color emerald = Color(0xFF063D35);
const Color emeraldLight = Color(0xFF0D5A4B);
const Color gold = Color(0xFFD6B36A);
const Color cream = Color(0xFFF7F5EF);
const Color ink = Color(0xFF18332E);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  if (supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty) {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseKey,
    );
  }

  runApp(const PharmaGuideApp());
}

class PharmaGuideApp extends StatelessWidget {
  const PharmaGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PharmaGuide Egypt',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: emerald,
          primary: emerald,
          secondary: gold,
          surface: Colors.white,
        ),
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: emerald,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedTab = 0;
  final TextEditingController searchController = TextEditingController();

  Timer? searchTimer;
  List<Map<String, dynamic>> searchResults = [];
  bool isSearching = false;
  String? searchError;

  bool get supabaseReady {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    searchTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void onSearchChanged(String value) {
    searchTimer?.cancel();

    if (value.trim().isEmpty) {
      setState(() {
        searchResults = [];
        searchError = null;
        isSearching = false;
      });
      return;
    }

    searchTimer = Timer(
      const Duration(milliseconds: 450),
      () => searchMedicines(value.trim()),
    );
  }

  Future<void> searchMedicines(String query) async {
    if (!supabaseReady) {
      setState(() {
        searchResults = [];
        isSearching = false;
        searchError = 'البحث غير متصل حالياً بقاعدة البيانات';
      });
      return;
    }

    setState(() {
      isSearching = true;
      searchError = null;
    });

    try {
      final result = await Supabase.instance.client
          .from('medicines')
          .select(
            'id, brand_name, brand_name_ar, strength_text, dosage_form',
          )
          .eq('is_published', true)
          .or(
            'brand_name.ilike.%$query%,'
            'brand_name_ar.ilike.%$query%',
          )
          .limit(30);

      if (!mounted) return;

      setState(() {
        searchResults = List<Map<String, dynamic>>.from(result);
        isSearching = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSearching = false;
        searchError = 'حدث خطأ أثناء البحث. حاول مرة أخرى.';
      });
    }
  }

  void openSection(String title, IconData icon) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SectionScreen(
          title: title,
          icon: icon,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: selectedTab,
            children: [
              buildHome(),
              buildMedicines(),
              buildTools(),
              buildProfile(),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: gold.withOpacity(0.20),
          selectedIndex: selectedTab,
          onDestinationSelected: (index) {
            setState(() => selectedTab = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: emerald),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.medication_outlined),
              selectedIcon: Icon(Icons.medication, color: emerald),
              label: 'الأدوية',
            ),
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate, color: emerald),
              label: 'الأدوات',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: emerald),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHome() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        buildHeader(),
        const SizedBox(height: 22),
        buildWelcomeCard(),
        const SizedBox(height: 24),
        const SectionHeading(
          title: 'ابحث عن دواء',
          subtitle: 'الاسم التجاري أو الاسم العلمي',
        ),
        const SizedBox(height: 12),
        buildSearchBox(),
        if (searchController.text.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          buildSearchResults(),
        ],
        const SizedBox(height: 26),
        const SectionHeading(
          title: 'الأقسام الرئيسية',
          subtitle: 'كل ما تحتاجه في مكان واحد',
        ),
        const SizedBox(height: 14),
        buildMainSections(),
        const SizedBox(height: 24),
        buildSafetyCard(),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'PharmaGuide Egypt • الإصدار 1.0',
            style: TextStyle(
              color: Colors.black45,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildHeader() {
    return Row(
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: emerald,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.medical_services_outlined,
            color: gold,
            size: 27,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PharmaGuide',
                style: TextStyle(
                  color: emerald,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                'EGYPT  •  MEDICAL REFERENCE',
                style: TextStyle(
                  color: Colors.black45,
                  fontSize: 9,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('التنبيهات ستتوفر قريباً'),
              ),
            );
          },
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: emerald,
            size: 27,
          ),
        ),
      ],
    );
  }

  Widget buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [emerald, emeraldLight],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: emerald.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: -8,
            bottom: -18,
            child: Icon(
              Icons.medical_services_outlined,
              size: 115,
              color: Colors.white.withOpacity(0.07),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: gold.withOpacity(0.17),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: gold.withOpacity(0.45),
                  ),
                ),
                child: const Text(
                  'YOUR PHARMACEUTICAL GUIDE',
                  style: TextStyle(
                    color: gold,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'مرجعك الصيدلي المتكامل',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'معلومات دوائية وأدوات مساعدة لدعم القرار الصيدلي.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.82),
                  fontSize: 13,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 17),
              Row(
                children: [
                  const Icon(
                    Icons.verified_outlined,
                    color: gold,
                    size: 17,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'المعرفة الدوائية تبدأ من هنا',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildSearchBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE7E3D8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: onSearchChanged,
        textInputAction: TextInputAction.search,
        onSubmitted: searchMedicines,
        decoration: InputDecoration(
          hintText: 'ابحث باسم الدواء...',
          hintStyle: const TextStyle(
            color: Colors.black38,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: emerald,
            size: 25,
          ),
          suffixIcon: IconButton(
            onPressed: () {
              searchController.clear();
              onSearchChanged('');
            },
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.black38,
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 17),
        ),
      ),
    );
  }

  Widget buildSearchResults() {
    if (isSearching) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: CircularProgressIndicator(color: emerald),
        ),
      );
    }

    if (searchError != null) {
      return ResultMessage(
        icon: Icons.cloud_off_outlined,
        message: searchError!,
      );
    }

    if (searchResults.isEmpty) {
      return const ResultMessage(
        icon: Icons.search_off_rounded,
        message: 'لا توجد نتائج منشورة مطابقة للبحث',
      );
    }

    return Column(
      children: searchResults.map((medicine) {
        final name = medicine['brand_name_ar']?.toString().isNotEmpty == true
            ? medicine['brand_name_ar'].toString()
            : medicine['brand_name']?.toString() ?? 'دواء';

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: const BorderSide(color: Color(0xFFEAE6DC)),
          ),
          child: ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: emerald.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.medication_outlined,
                color: emerald,
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(
                color: ink,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              [
                medicine['strength_text'],
                medicine['dosage_form'],
              ].where((e) => e != null && e.toString().isNotEmpty).join(' • '),
              style: const TextStyle(fontSize: 11),
            ),
            trailing: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: gold,
              size: 15,
            ),
            onTap: () {
              openSection('تفاصيل الدواء: $name', Icons.medication);
            },
          ),
        );
      }).toList(),
    );
  }

  Widget buildMainSections() {
    final sections = [
      SectionItem(
        'قاعدة الأدوية',
        'الأسماء والتركيبات والتركيزات',
        Icons.medication_outlined,
      ),
      SectionItem(
        'المثائل والبدائل',
        'المثائل والبدائل الدوائية',
        Icons.compare_arrows_rounded,
      ),
      SectionItem(
        'التداخلات الدوائية',
        'معلومات السلامة والتداخلات',
        Icons.warning_amber_rounded,
      ),
      SectionItem(
        'حساب الجرعات',
        'أدوات الحساب الدوائي',
        Icons.calculate_outlined,
      ),
      SectionItem(
        'تحليل الروشتة',
        'مراجعة الوصفة الدوائية',
        Icons.receipt_long_outlined,
      ),
      SectionItem(
        'المساعد الذكي',
        'مساعدة في الوصول للمعلومات',
        Icons.auto_awesome_outlined,
      ),
      SectionItem(
        'التحديثات الدوائية',
        'آخر الأخبار والمستجدات',
        Icons.campaign_outlined,
      ),
      SectionItem(
        'التعليم الطبي',
        'مراجع ومعلومات تعليمية',
        Icons.school_outlined,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sections.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.25,
      ),
      itemBuilder: (context, index) {
        final item = sections[index];

        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => openSection(item.title, item.icon),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEAE6DC)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 39,
                  width: 39,
                  decoration: BoxDecoration(
                    color: emerald.withOpacity(0.09),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    item.icon,
                    color: emerald,
                    size: 22,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: emerald,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 10,
                        height: 1.4,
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

  Widget buildSafetyCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EBDD),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withOpacity(0.5)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.health_and_safety_outlined,
            color: emerald,
            size: 25,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تنبيه مهني',
                  style: TextStyle(
                    color: emerald,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'المعلومات المرجعية لا تغني عن مراجعة المصادر المعتمدة والحكم الطبي المهني.',
                  style: TextStyle(
                    color: ink,
                    fontSize: 11,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMedicines() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const PageTitle(
          title: 'قاعدة الأدوية',
          subtitle: 'البحث والوصول إلى المعلومات الدوائية',
        ),
        const SizedBox(height: 18),
        buildSearchBox(),
        const SizedBox(height: 12),
        buildSearchResults(),
      ],
    );
  }

  Widget buildTools() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const PageTitle(
          title: 'الأدوات الصيدلية',
          subtitle: 'أدوات مساعدة للممارسة الصيدلية',
        ),
        const SizedBox(height: 18),
        SectionTile(
          title: 'حساب الجرعات',
          subtitle: 'أداة حساب الجرعات',
          icon: Icons.calculate_outlined,
          onTap: () => openSection('حساب الجرعات', Icons.calculate),
        ),
        SectionTile(
          title: 'تحليل الروشتة',
          subtitle: 'مراجعة الوصفة الدوائية',
          icon: Icons.receipt_long_outlined,
          onTap: () => openSection('تحليل الروشتة', Icons.receipt_long),
        ),
        SectionTile(
          title: 'التداخلات الدوائية',
          subtitle: 'مراجعة معلومات التداخلات',
          icon: Icons.warning_amber_outlined,
          onTap: () => openSection('التداخلات الدوائية', Icons.warning),
        ),
      ],
    );
  }

  Widget buildProfile() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const PageTitle(
          title: 'حسابي',
          subtitle: 'ملف المستخدم والإعدادات',
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: emerald,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person_outline,
                  color: emerald,
                  size: 35,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'مرحباً بك في PharmaGuide',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'ملفك المهني قريباً',
                style: TextStyle(color: gold, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionTile(
          title: 'الإعدادات',
          subtitle: 'إعدادات التطبيق واللغة',
          icon: Icons.settings_outlined,
        ),
        const SectionTile(
          title: 'عن التطبيق',
          subtitle: 'PharmaGuide Egypt',
          icon: Icons.info_outline,
        ),
      ],
    );
  }
}

class SectionScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const SectionScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: emerald,
              fontSize: 17,
            ),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    color: emerald.withOpacity(0.09),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(icon, color: emerald, size: 43),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  style: const TextStyle(
                    color: emerald,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'سيتم تجهيز محتوى هذا القسم وربطه بقاعدة البيانات في مرحلة التطوير التالية.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    height: 1.7,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionItem {
  final String title;
  final String subtitle;
  final IconData icon;

  SectionItem(this.title, this.subtitle, this.icon);
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const SectionHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: emerald,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.black45,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class PageTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const PageTitle({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: emerald,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.black45,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class SectionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  const SectionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Color(0xFFEAE6DC)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: emerald, size: 25),
        title: Text(
          title,
          style: const TextStyle(
            color: emerald,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 11),
        ),
        trailing: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 14,
          color: gold,
        ),
      ),
    );
  }
}

class ResultMessage extends StatelessWidget {
  final IconData icon;
  final String message;

  const ResultMessage({
    super.key,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAE6DC)),
      ),
      child: Row(
        children: [
          Icon(icon, color: emerald),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
