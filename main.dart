import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyanPortfolioApp());
}

enum CertStatus { pending, verified, rejected }

class CertificateItem {
  final String id;
  final String title;
  final String issuer;
  final String country;
  final String year;
  final String courseUrl;
  final String ownerName;
  CertStatus status;

  CertificateItem({
    required this.id,
    required this.title,
    required this.issuer,
    required this.country,
    required this.year,
    required this.courseUrl,
    required this.ownerName,
    this.status = CertStatus.pending,
  });
}

class MyanPortfolioApp extends StatefulWidget {
  const MyanPortfolioApp({super.key});

  @override
  State<MyanPortfolioApp> createState() => _MyanPortfolioAppState();
}

class _MyanPortfolioAppState extends State<MyanPortfolioApp> {
  bool isDark = true;
  bool isBurmese = false;
  bool isSignedIn = false;
  String userName = 'LYNX Member';
  String userRole = 'Full-Stack & Product Designer';
  int navIndex = 0;

  final List<CertificateItem> certs = [
    CertificateItem(
      id: 'c1',
      title: 'B.C.Sc. Computer Science',
      issuer: 'University of Computer Studies, Yangon (UCSY)',
      country: 'Myanmar',
      year: '2024',
      courseUrl: 'https://ucsy.edu.mm',
      ownerName: 'Aung Kyaw',
      status: CertStatus.verified,
    ),
    CertificateItem(
      id: 'c2',
      title: 'Google UX Design Professional Certificate',
      issuer: 'Coursera / Google',
      country: 'Global',
      year: '2025',
      courseUrl: 'https://www.coursera.org/professional-certificates/google-ux-design',
      ownerName: 'Aung Kyaw',
      status: CertStatus.verified,
    ),
    CertificateItem(
      id: 'c3',
      title: 'Diploma in Full-Stack Web Engineering',
      issuer: 'Myanmar Tech Academy',
      country: 'Myanmar',
      year: '2026',
      courseUrl: 'https://example.org/verify/mta-2026',
      ownerName: 'Aung Kyaw',
      status: CertStatus.pending,
    ),
  ];

  String t(String en, String my) => isBurmese ? my : en;

  @override
  Widget build(BuildContext context) {
    final bgColors = isDark
        ? const [Color(0xFF060B18), Color(0xFF0E1D3B), Color(0xFF151238)]
        : const [Color(0xFFEFF6FF), Color(0xFFE0E7FF), Color(0xFFF0FDFA)];

    return MaterialApp(
      title: 'Myan Portfolio',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0EA5E9)),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
        ),
      ),
      home: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bgColors,
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'Myan Portfolio',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => setState(() => isBurmese = !isBurmese),
                child: Text(isBurmese ? 'EN' : 'မြန်မာ'),
              ),
              IconButton(
                tooltip: t('Toggle Day/Night', 'နေ့ / ည ပြောင်းရန်'),
                icon: Icon(isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round),
                onPressed: () => setState(() => isDark = !isDark),
              ),
            ],
          ),
          body: !isSignedIn ? _buildAuthView() : _buildActiveTab(),
          bottomNavigationBar: isSignedIn
              ? NavigationBar(
                  selectedIndex: navIndex,
                  onDestinationSelected: (i) => setState(() => navIndex = i),
                  destinations: [
                    NavigationDestination(icon: const Icon(Icons.public), label: t('Explore', 'ရှာဖွေရန်')),
                    NavigationDestination(icon: const Icon(Icons.badge_outlined), label: t('Profile', 'ပရိုဖိုင်')),
                    NavigationDestination(icon: const Icon(Icons.verified_user_outlined), label: t('MM Verify', 'အတည်ပြု')),
                    NavigationDestination(icon: const Icon(Icons.settings_outlined), label: t('Settings', 'ဆက်တင်')),
                  ],
                )
              : null,
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(16)}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.68),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.16) : Colors.white.withOpacity(0.9),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildAuthView() {
    bool ageConfirmed = false;
    final nameCtrl = TextEditingController(text: userName);
    return StatefulBuilder(
      builder: (ctx, setLocal) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _glassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.workspace_premium, size: 48, color: Color(0xFF38BDF8)),
                const SizedBox(height: 12),
                Text(
                  t('Myan Portfolio', 'Myan Portfolio'),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  t(
                    'Free global portfolio & verified certificate showcase to land better professional jobs.',
                    'ပိုမိုကောင်းမွန်သော အလုပ်အကိုင်များ ရရှိရန် အခမဲ့ ကမ္ဘာလုံးဆိုင်ရာ အသိအမှတ်ပြု ပရိုဖိုင်။',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(height: isBurmese ? 1.7 : 1.4, fontSize: 13),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: t('Full Name', 'အမည်အပြည့်အစုံ'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: ageConfirmed,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setLocal(() => ageConfirmed = v ?? false),
                  title: Text(
                    t('I confirm I am 18 years or older', 'ကျွန်ုပ်သည် အသက် ၁၈ နှစ်နှင့်အထက် ဖြစ်ကြောင်း အတည်ပြုပါသည်'),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: ageConfirmed
                        ? () => setState(() {
                              userName = nameCtrl.text.trim().isEmpty ? 'LYNX Member' : nameCtrl.text.trim();
                              isSignedIn = true;
                            })
                        : null,
                    child: Text(t('Sign In / Create Account', 'ဝင်မည် / အကောင့်ဖွင့်မည်')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTab() {
    switch (navIndex) {
      case 0:
        return _buildExplore();
      case 1:
        return _buildProfile();
      case 2:
        return _buildMyanmarVerify();
      default:
        return _buildSettingsAndAbout();
    }
  }

  Widget _buildExplore() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('Worldwide Verified Portfolios', 'ကမ္ဘာတစ်ဝှမ်း အတည်ပြု ပရိုဖိုင်များ'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                t(
                  'Discover top talent with verified degrees, global certificates, and interactive links.',
                  'အတည်ပြုထားသော ဘွဲ့လက်မှတ်များ၊ သင်တန်းလက်မှတ်များနှင့် ပရိုဖိုင်လင့်များကို လေ့လာပါ။',
                ),
                style: TextStyle(height: isBurmese ? 1.7 : 1.4, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...certs.where((c) => c.status == CertStatus.verified).map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _glassCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(child: Icon(Icons.verified, color: Colors.tealAccent)),
                    title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${c.ownerName} • ${c.issuer} (${c.country}, ${c.year})'),
                    trailing: IconButton(
                      icon: const Icon(Icons.open_in_new),
                      onPressed: () => launchUrl(Uri.parse(c.courseUrl)),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildProfile() {
    final verified = certs.where((c) => c.status == CertStatus.verified).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _glassCard(
          child: Column(
            children: [
              const CircleAvatar(radius: 34, child: Icon(Icons.person, size: 36)),
              const SizedBox(height: 10),
              Text(userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(userRole, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 10),
              Text(
                '${verified.length} ${t("Verified Certificates", "အတည်ပြု လက်မှတ်များ")}',
                style: const TextStyle(color: Color(0xFF2DD4BF), fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...verified.map(
          (c) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _glassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.workspace_premium, color: Color(0xFF2DD4BF)),
                title: Text(c.title),
                subtitle: Text('${c.issuer} • ${c.year}'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMyanmarVerify() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _glassCard(
          child: Text(
            t(
              'Myanmar Educational MM Portal: Companies, institutes, and academies confirm certificates before they appear on public profiles.',
              'Myanmar Educational MM စနစ်: ကုမ္ပဏီ၊ သင်တန်းကျောင်းနှင့် အကယ်ဒမီများမှ အတည်ပြုပြီးမှသာ ပရိုဖိုင်တွင် ပြသမည်။',
            ),
            style: TextStyle(height: isBurmese ? 1.7 : 1.4, fontSize: 13),
          ),
        ),
        const SizedBox(height: 12),
        ...certs.map(
          (c) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _glassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('${c.issuer} (${c.country}, ${c.year})', style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(label: Text(c.status.name.toUpperCase())),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => setState(() => c.status = CertStatus.verified),
                            child: Text(t('Authorize', 'အတည်ပြု')),
                          ),
                          TextButton(
                            onPressed: () => setState(() => c.status = CertStatus.rejected),
                            child: Text(t('Reject', 'ငြင်းပယ်')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsAndAbout() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _glassCard(
          child: Column(
            children: [
              SwitchListTile(
                title: Text(t('Night Mode', 'ညဘက်မုဒ်')),
                value: isDark,
                onChanged: (v) => setState(() => isDark = v),
              ),
              SwitchListTile(
                title: Text(t('Myanmar Language (မြန်မာ)', 'မြန်မာဘာသာ')),
                value: isBurmese,
                onChanged: (v) => setState(() => isBurmese = v),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: Text(t('Sign Out', 'အကောင့်ထွက်မည်')),
                onTap: () => setState(() => isSignedIn = false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t('About Myan Portfolio', 'Myan Portfolio အကြောင်း'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'Myan Portfolio is a free global portfolio platform designed to help professionals 18+ showcase verified degrees, certificates, links, and work to win better jobs worldwide.',
                style: TextStyle(fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 10),
              const Text('Open Source License: MIT License', style: TextStyle(fontWeight: FontWeight.w600)),
              const Text('© 2026 LYNX. All rights reserved.', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}
