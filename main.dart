```dart
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyanPortfolioApp());
}

// ==================== MODELS ====================

enum CertStatus { pending, verified, rejected }

class CertificateItem {
  final String id;
  final String title;
  final String issuer;
  final String country;
  final String year;
  final String courseUrl;
  final String referenceContact;
  final String ownerName;
  CertStatus status;

  CertificateItem({
    required this.id,
    required this.title,
    required this.issuer,
    required this.country,
    required this.year,
    required this.courseUrl,
    this.referenceContact = '',
    required this.ownerName,
    this.status = CertStatus.pending,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'issuer': issuer,
        'country': country,
        'year': year,
        'courseUrl': courseUrl,
        'referenceContact': referenceContact,
        'ownerName': ownerName,
        'status': status.name,
      };

  factory CertificateItem.fromJson(Map<String, dynamic> j) {
    final s = j['status'] as String? ?? 'pending';
    CertStatus st = CertStatus.pending;
    if (s == 'verified') st = CertStatus.verified;
    if (s == 'rejected') st = CertStatus.rejected;
    return CertificateItem(
      id: j['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: j['title'] as String? ?? '',
      issuer: j['issuer'] as String? ?? '',
      country: j['country'] as String? ?? 'Myanmar',
      year: j['year'] as String? ?? '2026',
      courseUrl: j['courseUrl'] as String? ?? '',
      referenceContact: j['referenceContact'] as String? ?? '',
      ownerName: j['ownerName'] as String? ?? 'Member',
      status: st,
    );
  }
}

class SmartLink {
  final String id;
  final String title;
  final String url;

  SmartLink({required this.id, required this.title, required this.url});

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'url': url};

  factory SmartLink.fromJson(Map<String, dynamic> j) => SmartLink(
        id: j['id'] as String? ?? '',
        title: j['title'] as String? ?? '',
        url: j['url'] as String? ?? '',
      );
}

class MemberProfile {
  final String id;
  final String name;
  final String role;
  final String country;
  final String bio;
  final int yearsExp;
  final int verifiedCerts;
  final int references;
  final int followers;
  final List<String> skills;
  final List<Color> gradient;
  final bool isRecruiter;
  bool isFollowing;
  bool isFriend;

  MemberProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.country,
    required this.bio,
    required this.yearsExp,
    required this.verifiedCerts,
    required this.references,
    required this.followers,
    required this.skills,
    required this.gradient,
    this.isRecruiter = false,
    this.isFollowing = false,
    this.isFriend = false,
  });

  int get tierScore =>
      (verifiedCerts * 30) + (yearsExp * 15) + (references * 10) + (followers * 2);
}

class FeedPost {
  final String id;
  final String authorId;
  final String authorName;
  final String authorRole;
  final String country;
  final String content;
  final String tag;
  final String timeAgo;
  int likes;
  bool liked;

  FeedPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorRole,
    required this.country,
    required this.content,
    required this.tag,
    required this.timeAgo,
    this.likes = 0,
    this.liked = false,
  });
}

class ChatMessage {
  final String id;
  final String peerId;
  final String sender;
  final String text;
  final String time;

  ChatMessage({
    required this.id,
    required this.peerId,
    required this.sender,
    required this.text,
    required this.time,
  });
}

// ==================== APP ROOT ====================

class MyanPortfolioApp extends StatefulWidget {
  const MyanPortfolioApp({super.key});

  @override
  State<MyanPortfolioApp> createState() => _MyanPortfolioAppState();
}

class _MyanPortfolioAppState extends State<MyanPortfolioApp> {
  // Theme & Language
  bool isDark = true;
  bool isBurmese = false;

  // Auth & 24h Session
  bool isSignedIn = false;
  bool isSignUpMode = true; // Force awareness that sign up is required
  bool ageConfirmed = false;
  int sessionExpiresAtMs = 0;

  // Active Tab: 0=Feed, 1=Top Tier, 2=Profile, 3=MM Verify, 4=Settings
  int navIndex = 0;
  String activePlan = 'Free'; // Free, Monthly (4,900 Ks), Yearly (39,900 Ks), TopTierFree
  bool isRecruiterAccount = false;
  String verifyFilter = 'ALL';

  // User Profile Data
  String userName = '';
  String userEmail = '';
  String userRole = 'Full-Stack Developer & Designer';
  String userCountry = 'Myanmar';
  String userBio = 'Building verified digital products and seeking global career opportunities.';
  int userYearsExp = 2;
  int userReferences = 1;

  // Controllers
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _roleCtrl = TextEditingController();
  final TextEditingController _postCtrl = TextEditingController();

  // Data Lists
  List<SmartLink> links = [
    SmartLink(id: 'l1', title: 'Resume & CV', url: 'https://myanportfolio.app/cv'),
    SmartLink(id: 'l2', title: 'Case Studies & Portfolio', url: 'https://myanportfolio.app/work'),
    SmartLink(id: 'l3', title: 'GitHub & Open Source (MIT)', url: 'https://github.com'),
  ];

  List<CertificateItem> certs = [
    CertificateItem(
      id: 'c1',
      title: 'B.C.Sc. Computer Science',
      issuer: 'University of Computer Studies, Yangon (UCSY)',
      country: 'Myanmar',
      year: '2024',
      courseUrl: 'https://ucsy.edu.mm',
      referenceContact: 'registrar@ucsy.edu.mm',
      ownerName: 'You',
      status: CertStatus.verified,
    ),
    CertificateItem(
      id: 'c2',
      title: 'Diploma in Full-Stack Engineering',
      issuer: 'Myanmar Digital Academy',
      country: 'Myanmar',
      year: '2026',
      courseUrl: 'https://example.org/verify/mda-2026',
      referenceContact: 'verify@mda.edu.mm',
      ownerName: 'You',
      status: CertStatus.pending,
    ),
  ];

  late List<MemberProfile> members;
  late List<FeedPost> posts;
  List<ChatMessage> chats = [];

  @override
  void initState() {
    super.initState();
    _seedCommunityData();
    _loadSessionAndData();
  }

  void _seedCommunityData() {
    members = [
      MemberProfile(
        id: 'm1',
        name: 'Su Myat Noe',
        role: 'Lead Product Designer',
        country: 'Myanmar',
        bio: 'Senior UI/UX designer crafting liquid-glass mobile products and localized Myanmar experiences.',
        yearsExp: 7,
        verifiedCerts: 6,
        references: 5,
        followers: 142,
        skills: ['UI/UX', 'Figma', 'Design Systems', 'Flutter'],
        gradient: const [Color(0xFF06B6D4), Color(0xFF2563EB)],
      ),
      MemberProfile(
        id: 'm2',
        name: 'Kenji Sato',
        role: 'Principal Cloud Architect',
        country: 'Japan',
        bio: 'Building 24/7 fault-tolerant cloud platforms and zero-trust security pipelines across APAC.',
        yearsExp: 9,
        verifiedCerts: 5,
        references: 4,
        followers: 118,
        skills: ['AWS', 'Kubernetes', 'Rust', 'Security'],
        gradient: const [Color(0xFF6366F1), Color(0xFF9333EA)],
      ),
      MemberProfile(
        id: 'm3',
        name: 'Min Khant',
        role: 'Staff Flutter & Rust Engineer',
        country: 'Singapore',
        bio: 'Shipping cross-platform mobile apps with offline-first engines and high-trust verification.',
        yearsExp: 6,
        verifiedCerts: 5,
        references: 3,
        followers: 96,
        skills: ['Flutter', 'Dart', 'Rust', 'PostgreSQL'],
        gradient: const [Color(0xFF10B981), Color(0xFF0D9488)],
      ),
      MemberProfile(
        id: 'm4',
        name: 'Thiri Win',
        role: 'Senior AI & NLP Engineer',
        country: 'Myanmar',
        bio: 'Working on Burmese Unicode NLP, on-device speech models, and enterprise analytics.',
        yearsExp: 4,
        verifiedCerts: 3,
        references: 2,
        followers: 64,
        skills: ['Python', 'PyTorch', 'NLP', 'SQL'],
        gradient: const [Color(0xFFEC4899), Color(0xFFE11D48)],
      ),
      MemberProfile(
        id: 'm5',
        name: 'Apex Global Talent',
        role: 'Verified Tech Recruiter',
        country: 'Singapore',
        bio: 'Connecting verified Myanmar & ASEAN engineers with remote roles in Japan, Singapore, and EU.',
        yearsExp: 8,
        verifiedCerts: 2,
        references: 6,
        followers: 210,
        skills: ['Hiring', 'Tech Recruiting', 'Remote Roles'],
        gradient: const [Color(0xFFF59E0B), Color(0xFFEA580C)],
        isRecruiter: true,
      ),
    ];

    posts = [
      FeedPost(
        id: 'p1',
        authorId: 'm1',
        authorName: 'Su Myat Noe',
        authorRole: 'Lead Product Designer',
        country: 'Myanmar',
        content: 'Just got my 6th certificate verified through Myanmar Educational MM! Happy to mentor juniors on liquid-glass UI and career portfolios.',
        tag: 'Certificate Verified',
        timeAgo: '12m ago',
        likes: 28,
      ),
      FeedPost(
        id: 'p2',
        authorId: 'm5',
        authorName: 'Apex Global Talent',
        authorRole: 'Verified Tech Recruiter',
        country: 'Singapore',
        content: 'Hiring 3 remote Flutter & Cloud Engineers (Myanmar / ASEAN). Top Tier #1–#3 Myan Portfolio members get FREE priority interview fast-track!',
        tag: 'Recruiter Opportunity',
        timeAgo: '1h ago',
        likes: 54,
      ),
      FeedPost(
        id: 'p3',
        authorId: 'm2',
        authorName: 'Kenji Sato',
        authorRole: 'Principal Cloud Architect',
        country: 'Japan',
        content: 'Tip for landing global jobs: keep your certificate course URLs public and attach at least 2 verified manager references to reach Top Tier.',
        tag: 'Career Tip',
        timeAgo: '3h ago',
        likes: 41,
      ),
    ];

    chats = [
      ChatMessage(
        id: 'cm1',
        peerId: 'm5',
        sender: 'Apex Global Talent',
        text: 'Welcome to Myan Portfolio! Complete your verified certificates or upgrade to our recruiter plan for 100% job matching.',
        time: 'Now',
      ),
    ];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _roleCtrl.dispose();
    _postCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSessionAndData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expires = prefs.getInt('mp_v3_expires') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      final validSession = expires > now && (prefs.getBool('mp_v3_signed') ?? false);

      if (!mounted) return;
      setState(() {
        isDark = prefs.getBool('mp_v3_dark') ?? true;
        isBurmese = prefs.getBool('mp_v3_mm') ?? false;
        activePlan = prefs.getString('mp_v3_plan') ?? 'Free';
        isRecruiterAccount = prefs.getBool('mp_v3_recruiter') ?? false;
        userName = prefs.getString('mp_v3_name') ?? '';
        userEmail = prefs.getString('mp_v3_email') ?? '';
        userRole = prefs.getString('mp_v3_role') ?? userRole;
        userCountry = prefs.getString('mp_v3_country') ?? userCountry;
        userBio = prefs.getString('mp_v3_bio') ?? userBio;
        userYearsExp = prefs.getInt('mp_v3_exp') ?? 2;
        userReferences = prefs.getInt('mp_v3_refs') ?? 1;

        final rawCerts = prefs.getString('mp_v3_certs');
        if (rawCerts != null && rawCerts.isNotEmpty) {
          final list = jsonDecode(rawCerts) as List<dynamic>;
          certs = list.map((e) => CertificateItem.fromJson(e as Map<String, dynamic>)).toList();
        }
        final rawLinks = prefs.getString('mp_v3_links');
        if (rawLinks != null && rawLinks.isNotEmpty) {
          final list = jsonDecode(rawLinks) as List<dynamic>;
          links = list.map((e) => SmartLink.fromJson(e as Map<String, dynamic>)).toList();
        }

        if (validSession && userEmail.isNotEmpty) {
          isSignedIn = true;
          sessionExpiresAtMs = expires;
        } else {
          isSignedIn = false;
          sessionExpiresAtMs = 0;
        }
      });
    } catch (_) {}
  }

  Future<void> _saveAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('mp_v3_dark', isDark);
      await prefs.setBool('mp_v3_mm', isBurmese);
      await prefs.setBool('mp_v3_signed', isSignedIn);
      await prefs.setInt('mp_v3_expires', sessionExpiresAtMs);
      await prefs.setString('mp_v3_plan', activePlan);
      await prefs.setBool('mp_v3_recruiter', isRecruiterAccount);
      await prefs.setString('mp_v3_name', userName);
      await prefs.setString('mp_v3_email', userEmail);
      await prefs.setString('mp_v3_role', userRole);
      await prefs.setString('mp_v3_country', userCountry);
      await prefs.setString('mp_v3_bio', userBio);
      await prefs.setInt('mp_v3_exp', userYearsExp);
      await prefs.setInt('mp_v3_refs', userReferences);
      await prefs.setString('mp_v3_certs', jsonEncode(certs.map((c) => c.toJson()).toList()));
      await prefs.setString('mp_v3_links', jsonEncode(links.map((l) => l.toJson()).toList()));
    } catch (_) {}
  }

  String t(String en, String mm) => isBurmese ? mm : en;

  Color get textMain => isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
  Color get textMuted => isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
  Color get cyan => isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);
  Color get indigo => const Color(0xFF6366F1);
  Color get magenta => const Color(0xFFEC4899);
  Color get emerald => isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
  double get bh => isBurmese ? 1.72 : 1.45;

  int get myVerifiedCount => certs.where((c) => c.status == CertStatus.verified).length;
  int get myTierScore => (myVerifiedCount * 30) + (userYearsExp * 15) + (userReferences * 10) + 12;

  List<MemberProfile> get rankedLeaderboard {
    final me = MemberProfile(
      id: 'me',
      name: userName.isEmpty ? 'You' : userName,
      role: userRole,
      country: userCountry,
      bio: userBio,
      yearsExp: userYearsExp,
      verifiedCerts: myVerifiedCount,
      references: userReferences,
      followers: 6,
      skills: const ['Verified', 'Myan Portfolio'],
      gradient: const [Color(0xFF06B6D4), Color(0xFF6366F1)],
      isRecruiter: isRecruiterAccount,
    );
    final all = [...members, me];
    all.sort((a, b) => b.tierScore.compareTo(a.tierScore));
    return all;
  }

  String get sessionRemainingText {
    final diffMs = sessionExpiresAtMs - DateTime.now().millisecondsSinceEpoch;
    if (diffMs <= 0) return 'Expired';
    final hrs = (diffMs / 3600000).floor();
    final mins = ((diffMs % 3600000) / 60000).floor();
    return '${hrs}h ${mins}m left';
  }

  void _toast(BuildContext ctx, String msg, {bool error = false}) {
    ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? const Color(0xFFE11D48) : const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(msg, style: const TextStyle(color: Colors.white, fontSize: 13)),
      ),
    );
  }

  Future<void> _openUrl(BuildContext ctx, String raw) async {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      _toast(ctx, t('Invalid URL', 'လင့်ခ်မမှန်ကန်ပါ'), error: true);
      return;
    }
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (ctx.mounted) _toast(ctx, t('Unable to open link', 'လင့်ခ်ဖွင့်၍မရပါ'), error: true);
    }
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Myan Portfolio',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: Builder(
        builder: (ctx) => Stack(
          children: [
            _buildBackground(),
            Scaffold(
              backgroundColor: Colors.transparent,
              appBar: _buildAppBar(),
              body: SafeArea(
                child: isSignedIn ? _buildActiveTab(ctx) : _buildStrictAuthGate(ctx),
              ),
              bottomNavigationBar: isSignedIn ? _buildBottomNav() : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF0A0F1F), Color(0xFF0E1B3A), Color(0xFF19123B)]
                  : const [Color(0xFFEEF6FF), Color(0xFFE0E7FF), Color(0xFFE6FFFB)],
            ),
          ),
        ),
        Positioned(top: -60, left: -50, child: _orb(260, cyan.withOpacity(0.28))),
        Positioned(bottom: -70, right: -40, child: _orb(290, indigo.withOpacity(0.26))),
        Positioned(top: 260, right: 30, child: _orb(170, magenta.withOpacity(0.18))),
      ],
    );
  }

  Widget _orb(double s, Color c) => ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
        child: Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, color: c)),
      );

  Widget _glass({required Widget child, EdgeInsets padding = const EdgeInsets.all(16), double radius = 22, Color? border}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.75),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: border ?? (isDark ? Colors.white.withOpacity(0.15) : Colors.white.withOpacity(0.95)),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _chip(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Text(text, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
      );

  Widget _gradBtn(String label, VoidCallback? onTap, {IconData? icon, double height = 46}) => Opacity(
        opacity: onTap != null ? 1.0 : 0.45,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF6366F1), Color(0xFFEC4899)]),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
    
