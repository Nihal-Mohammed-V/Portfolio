class ImpactMetric {
  final String value;
  final String label;
  final String detail;

  const ImpactMetric({
    required this.value,
    required this.label,
    required this.detail,
  });
}

class ExperienceRole {
  final String title;
  final String period;

  const ExperienceRole({required this.title, required this.period});
}

class ExperienceItem {
  final String company;
  final String location;
  final String tenure;
  final List<ExperienceRole> roles;
  final List<String> highlights;
  final List<String> stack;

  const ExperienceItem({
    required this.company,
    required this.location,
    required this.tenure,
    required this.roles,
    required this.highlights,
    required this.stack,
  });
}

enum ProjectCategory { all, production, personal, freelance }

class PortfolioProject {
  final String index;
  final String title;
  final String subtitle;
  final String categoryLabel;
  final ProjectCategory category;
  final String statusLabel;
  final bool isLiveStore;
  final String summary;
  final List<String> highlights;
  final List<String> tech;
  final String? platforms;
  /// Optional real app screenshot asset path (populated once provided).
  final String? screenshotAsset;

  const PortfolioProject({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.categoryLabel,
    required this.category,
    required this.statusLabel,
    required this.isLiveStore,
    required this.summary,
    required this.highlights,
    required this.tech,
    this.platforms,
    this.screenshotAsset,
  });
}

class SkillGroup {
  final String index;
  final String title;
  final List<String> skills;

  const SkillGroup({
    required this.index,
    required this.title,
    required this.skills,
  });
}

class EducationItem {
  final String degree;
  final String institution;
  final String period;
  final String note;

  const EducationItem({
    required this.degree,
    required this.institution,
    required this.period,
    required this.note,
  });
}

class PortfolioData {
  PortfolioData._();

  static const String name = 'Nihal Mohammed';
  static const String monogram = 'NM.';
  static const String roleLine = 'Flutter Developer  ·  Android, iOS & Web';
  static const String location = 'Malappuram, Kerala, India';
  static const String phoneDisplay = '+91 8086752724';
  static const String phoneUrl = 'tel:+918086752724';
  static const String whatsappUrl = 'https://wa.me/918086752724';
  static const String email = 'nihalmohammedv25@gmail.com';
  static const String emailUrl = 'mailto:nihalmohammedv25@gmail.com';
  static const String githubUrl = 'https://github.com/Nihal-Mohammed-V';
  static const String linkedinUrl = 'https://www.linkedin.com/in/Nihal-Mohammed';
  static const String resumeFileName = 'Nihal_Mohammed_Flutter_Resume.pdf';

  static const String heroSummary =
      'Flutter Developer with 1.5 years of professional experience building mobile, '
      'tablet, and web applications in Dart. Delivered features across 6 production '
      'apps — 5 live on Google Play Store and Apple App Store — with strong focus on '
      'BLoC, Domain-Driven Design, native platform channels, and CI/CD.';

  static const List<ImpactMetric> metrics = [
    ImpactMetric(
      value: '1.5 yrs',
      label: 'Experience',
      detail: 'Production & internship',
    ),
    ImpactMetric(
      value: '6',
      label: 'Production Apps',
      detail: 'Mobile, tablet & web',
    ),
    ImpactMetric(
      value: '5',
      label: 'Live on Stores',
      detail: 'Play Store & App Store',
    ),
    ImpactMetric(
      value: '300+',
      label: 'REST Endpoints',
      detail: 'DDD & BLoC codebases',
    ),
    ImpactMetric(
      value: '10×',
      label: 'White-Label',
      detail: 'Store apps from 1 codebase',
    ),
  ];

  static const ExperienceItem experience = ExperienceItem(
    company: 'Cookee Apps LLP',
    location: 'Malappuram, Kerala',
    tenure: 'Aug 2025 – Present',
    roles: [
      ExperienceRole(
        title: 'Junior Flutter Developer',
        period: 'Feb 2026 – Present',
      ),
      ExperienceRole(
        title: 'Flutter Developer Intern',
        period: 'Aug 2025 – Jan 2026',
      ),
    ],
    highlights: [
      'Delivered features for 6 production Flutter applications inside an Agile team of 4 Flutter developers.',
      'Owned frontend and API integration end to end on 2 client projects, and built the full frontend plus ~80% of the integration on a third.',
      'Built native platform channels for Bluetooth, USB, and Wi-Fi thermal/QR printers by extending an existing Flutter package.',
      'Integrated Google Face Landmarker through native channels for KYC face verification, meeting strict client accuracy requirements.',
      'Eliminated race conditions and stuck print overlays by designing a process queue for a native floating-bubble overlay and async API calls.',
      'Structured maintainable DDD and BLoC codebases covering 300+ REST API endpoints, with real-time updates via SSE and WebSockets.',
      'Implemented build flavors for a white-label architecture designed to ship up to 10 store apps from one unified UI codebase.',
      'Configured GitHub Actions and Firebase App Distribution pipelines for APK, AAB, and iOS builds, including uploads to App Store Connect.',
      'Upgraded legacy apps from Flutter 3.25 for store compliance and improved stability on low-end devices using Crashlytics.',
    ],
    stack: [
      'Flutter',
      'Dart',
      'BLoC',
      'DDD',
      'Platform Channels',
      'SSE & WebSockets',
      'Build Flavors',
      'GitHub Actions',
      'Crashlytics',
    ],
  );

  static const List<PortfolioProject> projects = [
    PortfolioProject(
      index: '01',
      title: 'Customer Loyalty & QR Printing App',
      subtitle: 'Multi-interface hardware printing & customer engagement',
      categoryLabel: 'Production',
      category: ProjectCategory.production,
      statusLabel: 'Live · Play & App Store',
      isLiveStore: true,
      platforms: 'Android · iOS · Thermal Printers',
      summary:
          'Production loyalty workflows paired with reliable QR and receipt printing '
          'across Bluetooth, USB, and Wi-Fi thermal printers. Store links withheld per client policy.',
      highlights: [
        'Extended an existing Flutter package with custom native platform channels for BT, USB, and Wi-Fi printing.',
        'Designed a serialized process queue for the native floating-bubble overlay to eliminate race conditions.',
      ],
      tech: ['Flutter', 'Platform Channels', 'Thermal Print', 'BLoC', 'Process Queue'],
    ),
    PortfolioProject(
      index: '02',
      title: 'Gold Investment App',
      subtitle: 'Trading, investment schemes & native KYC verification',
      categoryLabel: 'Production',
      category: ProjectCategory.production,
      statusLabel: 'Live · Play & App Store',
      isLiveStore: true,
      platforms: 'Android · iOS',
      summary:
          'End-to-end gold trading and investment scheme screens backed by real-time '
          'pricing and native biometric KYC face verification. Store links withheld per client policy.',
      highlights: [
        'Integrated Google Face Landmarker via native channels for accurate in-app KYC face verification.',
        'Built responsive trading and savings scheme workflows with clean state isolation.',
      ],
      tech: ['Flutter', 'Face Landmarker', 'Native Channels', 'REST API', 'BLoC'],
    ),
    PortfolioProject(
      index: '03',
      title: 'Petroleum Pump Management Platform',
      subtitle: 'Cross-device operational suite for stations & supervisors',
      categoryLabel: 'Production',
      category: ProjectCategory.production,
      statusLabel: 'Live · Play & App Store',
      isLiveStore: true,
      platforms: 'Mobile · Tablet · Flutter Web',
      summary:
          'Operational workflows tailored across mobile phones, tablets, and Flutter Web '
          'with structured DDD architecture and real-time station updates. Store links withheld per client policy.',
      highlights: [
        'Designed adaptive layouts serving handheld mobile, counter tablet, and desktop web users from one codebase.',
        'Connected high-volume REST endpoints with live SSE / WebSocket event updates.',
      ],
      tech: ['Flutter Web', 'DDD', 'BLoC', 'SSE', 'WebSockets'],
    ),
    PortfolioProject(
      index: '04',
      title: 'B2B E-Commerce App',
      subtitle: 'Role-based wholesale ordering & white-label builds',
      categoryLabel: 'Production',
      category: ProjectCategory.production,
      statusLabel: 'Live · Play & App Store',
      isLiveStore: true,
      platforms: 'Android · iOS',
      summary:
          'Production B2B commerce application supporting role-based catalogs, pricing, '
          'and ordering workflows across white-label build flavors. Store links withheld per client policy.',
      highlights: [
        'Implemented role-based user experiences across product browsing, cart, and order tracking.',
        'Configured build flavors to ship multiple branded store apps from a unified UI codebase.',
      ],
      tech: ['Flutter', 'Build Flavors', 'BLoC', 'REST API', 'CI/CD'],
    ),
    PortfolioProject(
      index: '05',
      title: 'Education & Learning App',
      subtitle: 'Courses, e-books & webinars with secure playback',
      categoryLabel: 'Production',
      category: ProjectCategory.production,
      statusLabel: 'Live · Play & App Store',
      isLiveStore: true,
      platforms: 'Android · iOS',
      summary:
          'Learning platform delivering structured courses, digital e-books, and live '
          'webinars with protected media playback. Store links withheld per client policy.',
      highlights: [
        'Implemented secure video and PDF playback tailored for smooth performance on low-end devices.',
        'Upgraded legacy dependencies and improved release stability via Crashlytics monitoring.',
      ],
      tech: ['Flutter', 'Secure Video/PDF', 'Crashlytics', 'Firebase App Dist.'],
    ),
    PortfolioProject(
      index: '06',
      title: 'Dekozy E-Commerce App',
      subtitle: 'AR-enabled shopping app with companion web admin panel',
      categoryLabel: 'Personal',
      category: ProjectCategory.personal,
      statusLabel: 'Personal Build',
      isLiveStore: false,
      platforms: 'Android · iOS · Web Admin',
      summary:
          'Full-featured shopping experience combining AR product previews, Stripe '
          'checkout, Firebase backend services, Cloudinary media, and a web admin panel.',
      highlights: [
        'Built AR-based product previews and streamlined cart-to-Stripe checkout flows.',
        'Paired with a Flutter Web admin dashboard managing inventory, banners, orders, and media.',
      ],
      tech: ['Flutter', 'GetX', 'Firebase', 'Stripe', 'Cloudinary', 'AR'],
    ),
    PortfolioProject(
      index: '07',
      title: 'Rental Management App',
      subtitle: 'Barcode scanning, stock tracking & rental workflows',
      categoryLabel: 'Freelance',
      category: ProjectCategory.freelance,
      statusLabel: 'Client Delivery',
      isLiveStore: false,
      platforms: 'Android · Local Storage',
      summary:
          'Dedicated Flutter application for rental businesses featuring barcode scanning, '
          'real-time availability validation, inventory management, and rental tracking.',
      highlights: [
        'Streamlined item intake and dispatch with fast camera barcode scanning.',
        'Built dependable local persistence and rental status tracking for daily counter operations.',
      ],
      tech: ['Flutter', 'Barcode Scan', 'Hive', 'Inventory Ops'],
    ),
  ];

  static const List<SkillGroup> skillGroups = [
    SkillGroup(
      index: '01',
      title: 'Languages',
      skills: ['Dart', 'Java'],
    ),
    SkillGroup(
      index: '02',
      title: 'Mobile & Cross-Platform',
      skills: [
        'Flutter',
        'Flutter Web',
        'Android',
        'iOS',
        'Xcode',
        'Responsive UI',
        'Build Flavors (White-Label)',
      ],
    ),
    SkillGroup(
      index: '03',
      title: 'Architecture & State',
      skills: ['BLoC', 'DDD', 'GetX', 'GetIt', 'Freezed', 'AutoRoute'],
    ),
    SkillGroup(
      index: '04',
      title: 'APIs & Backend',
      skills: [
        'REST API',
        'WebSocket',
        'Server-Sent Events (SSE)',
        'Firebase (Auth, Firestore)',
        'Supabase',
        'Next.js',
        'NestJS',
        'PostgreSQL',
      ],
    ),
    SkillGroup(
      index: '05',
      title: 'Storage & Integrations',
      skills: [
        'SQLite (Sqflite)',
        'Hive',
        'Platform Channels',
        'Google Maps',
        'Stripe',
        'Cloudinary',
      ],
    ),
    SkillGroup(
      index: '06',
      title: 'DevOps & Testing',
      skills: [
        'Git',
        'GitHub Actions',
        'CI/CD',
        'Unit Testing',
        'Integration Testing',
        'Crashlytics',
        'Firebase App Distribution',
      ],
    ),
    SkillGroup(
      index: '07',
      title: 'Tools & Practices',
      skills: ['Agile', 'Jira', 'Trello', 'Figma', 'Slack', 'Cursor', 'Codex'],
    ),
  ];

  static const List<EducationItem> education = [
    EducationItem(
      degree: 'Master of Computer Applications (MCA)',
      institution: 'IGNOU · Distance Education',
      period: '2025 – Present',
      note: 'Currently in 3rd Semester',
    ),
    EducationItem(
      degree: 'Bachelor of Computer Applications (BCA)',
      institution: 'Nasra College of Arts and Science',
      period: '2022 – 2025',
      note: 'Undergraduate Degree in Computer Applications',
    ),
  ];
}
