import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_portfolio/core/data/portfolio_data.dart';
import 'package:flutter_portfolio/core/theme/editorial_theme.dart';
import 'package:flutter_portfolio/core/utils/resume_downloader.dart';
import 'package:flutter_portfolio/widgets/falling_name_3d.dart';
import 'package:flutter_portfolio/widgets/fluid_text/fluid_text.dart';
import 'package:flutter_portfolio/widgets/interactive_phone_3d.dart';
import 'package:flutter_portfolio/widgets/scroll_reveal.dart';
import 'package:flutter_portfolio/widgets/section_header.dart';
import 'package:flutter_portfolio/widgets/tilt_3d_card.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _experienceKey = GlobalKey();
  final GlobalKey _workKey = GlobalKey();
  final GlobalKey _skillsKey = GlobalKey();
  final GlobalKey _educationKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  bool _isScrolled = false;
  ProjectCategory _selectedCategory = ProjectCategory.all;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    final scrolled = _scrollController.offset > 16;
    if (scrolled != _isScrolled) {
      setState(() => _isScrolled = scrolled);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 620),
        curve: Curves.easeOutCubic,
        alignment: 0.04,
      );
    }
  }

  List<PortfolioProject> get _filteredProjects {
    if (_selectedCategory == ProjectCategory.all) {
      return PortfolioData.projects;
    }
    return PortfolioData.projects
        .where((p) => p.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final showCompactNav = MediaQuery.sizeOf(context).width < 900;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: EditorialColors.canvas,
      endDrawer: showCompactNav ? _buildMobileDrawer() : null,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            child: Column(
              children: [
                // Reserve space for sticky nav bar
                const SizedBox(height: 76),
                _buildHeroSection(context),
                _buildMetricsBand(context),
                _buildExperienceSection(context),
                _buildProjectsSection(context),
                _buildSkillsSection(context),
                _buildEducationSection(context),
                _buildContactFooter(context),
              ],
            ),
          ),

          // Sticky frosted editorial top bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopNav(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTopNav(BuildContext context) {
    final showCompactNav = MediaQuery.sizeOf(context).width < 900;
    final hPad = EditorialLayout.horizontalPadding(context);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 72,
          decoration: BoxDecoration(
            color: EditorialColors.canvas
                .withValues(alpha: _isScrolled ? 0.88 : 0.72),
            border: Border(
              bottom: BorderSide(
                color: _isScrolled
                    ? EditorialColors.border
                    : Colors.transparent,
                width: 1,
              ),
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: EditorialLayout.maxWidth,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Row(
                  children: [
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => _scrollTo(_heroKey),
                        child: Text(
                          PortfolioData.monogram,
                          style: EditorialTheme.display(
                            size: 22,
                            weight: FontWeight.w800,
                            letterSpacing: -0.04,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (!showCompactNav) ...[
                      _NavLink(
                        label: 'Experience',
                        onTap: () => _scrollTo(_experienceKey),
                      ),
                      _NavLink(
                        label: 'Work',
                        onTap: () => _scrollTo(_workKey),
                      ),
                      _NavLink(
                        label: 'Skills',
                        onTap: () => _scrollTo(_skillsKey),
                      ),
                      _NavLink(
                        label: 'Education',
                        onTap: () => _scrollTo(_educationKey),
                      ),
                      _NavLink(
                        label: 'Contact',
                        onTap: () => _scrollTo(_contactKey),
                      ),
                      const SizedBox(width: 14),
                      _EditorialButton(
                        label: 'Resume',
                        icon: Icons.download_rounded,
                        isPrimary: true,
                        compact: true,
                        onTap: downloadResume,
                      ),
                    ] else ...[
                      _EditorialButton(
                        label: 'Resume',
                        icon: Icons.download_rounded,
                        isPrimary: true,
                        compact: true,
                        onTap: downloadResume,
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () =>
                            _scaffoldKey.currentState?.openEndDrawer(),
                        icon: const Icon(
                          Icons.menu_rounded,
                          color: EditorialColors.inkPrimary,
                        ),
                        tooltip: 'Open navigation menu',
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileDrawer() {
    return Drawer(
      backgroundColor: EditorialColors.canvas,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    PortfolioData.monogram,
                    style: EditorialTheme.display(size: 24, weight: FontWeight.w800),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(color: EditorialColors.border),
              const SizedBox(height: 16),
              _DrawerItem('Experience', () {
                Navigator.of(context).pop();
                _scrollTo(_experienceKey);
              }),
              _DrawerItem('Selected Work', () {
                Navigator.of(context).pop();
                _scrollTo(_workKey);
              }),
              _DrawerItem('Capabilities', () {
                Navigator.of(context).pop();
                _scrollTo(_skillsKey);
              }),
              _DrawerItem('Education', () {
                Navigator.of(context).pop();
                _scrollTo(_educationKey);
              }),
              _DrawerItem('Contact', () {
                Navigator.of(context).pop();
                _scrollTo(_contactKey);
              }),
              const Spacer(),
              _EditorialButton(
                label: 'Download Resume (PDF)',
                icon: Icons.download_rounded,
                isPrimary: true,
                onTap: downloadResume,
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final isDesktop = EditorialLayout.isDesktop(context);
    final isMobile = EditorialLayout.isMobile(context);
    final hPad = EditorialLayout.horizontalPadding(context);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          PortfolioData.roleLine.toUpperCase(),
          style: EditorialTheme.mono(
            size: 11.5,
            weight: FontWeight.w500,
            color: EditorialColors.accent,
            letterSpacing: 0.14,
          ),
        ),
        const SizedBox(height: 20),
        FallingName3D(
          text: PortfolioData.name,
          style: EditorialTheme.display(
            size: isDesktop ? 64 : (isMobile ? 42 : 52),
            height: 1.02,
            letterSpacing: -0.04,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Production Flutter apps built for scale, stability, and polish.',
          style: EditorialTheme.heading(
            size: isDesktop ? 22 : 18,
            weight: FontWeight.w500,
            color: EditorialColors.inkSecondary,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: FluidText(
            paragraphs: const [PortfolioData.heroSummary],
            fontFamily: 'Inter, system-ui, sans-serif',
            fontSize: isMobile ? 14.5 : 15.5,
            fontWeight: FontWeight.w400,
            lineHeight: 1.62,
            textColor: EditorialColors.inkSecondary,
            highlightColor: EditorialColors.accent,
            padX: 0,
            padY: 4,
            onWheel: (deltaY, _) {
              if (!_scrollController.hasClients) return;
              final pos = _scrollController.position;
              final target = (pos.pixels + deltaY).clamp(
                pos.minScrollExtent,
                pos.maxScrollExtent,
              );
              if (target != pos.pixels) {
                _scrollController.jumpTo(target);
              }
            },
          ),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _EditorialButton(
              label: 'Download Resume',
              icon: Icons.download_rounded,
              isPrimary: true,
              onTap: downloadResume,
            ),
            _EditorialButton(
              label: 'View Selected Work',
              icon: Icons.arrow_downward_rounded,
              isPrimary: false,
              onTap: () => _scrollTo(_workKey),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 18,
          runSpacing: 10,
          children: [
            _TextSocialLink(
              label: 'GitHub',
              onTap: () => openExternalUrl(PortfolioData.githubUrl),
            ),
            _TextSocialLink(
              label: 'LinkedIn',
              onTap: () => openExternalUrl(PortfolioData.linkedinUrl),
            ),
            _TextSocialLink(
              label: 'Email',
              onTap: () => openExternalUrl(PortfolioData.emailUrl),
            ),
            _TextSocialLink(
              label: 'WhatsApp',
              onTap: () => openExternalUrl(PortfolioData.whatsappUrl),
            ),
          ],
        ),
      ],
    );

    return Container(
      key: _heroKey,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        hPad,
        isDesktop ? 56 : 32,
        hPad,
        isDesktop ? 64 : 44,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: EditorialLayout.maxWidth),
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 6, child: copy),
                    const SizedBox(width: 40),
                    const Expanded(
                      flex: 5,
                      child: Center(child: InteractivePhone3D()),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    copy,
                    const SizedBox(height: 44),
                    const Center(child: InteractivePhone3D()),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildMetricsBand(BuildContext context) {
    final hPad = EditorialLayout.horizontalPadding(context);
    final isMobile = EditorialLayout.isMobile(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: EditorialLayout.maxWidth),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 8),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: EditorialColors.border),
                bottom: BorderSide(color: EditorialColors.border),
              ),
            ),
            child: isMobile
                ? Wrap(
                    spacing: 24,
                    runSpacing: 22,
                    children: List.generate(
                      PortfolioData.metrics.length,
                      (i) => SizedBox(
                        width: (MediaQuery.sizeOf(context).width -
                                hPad * 2 -
                                44) /
                            2,
                        child: StaggeredReveal(
                          index: i,
                          offsetY: 14,
                          child: _MetricBlock(metric: PortfolioData.metrics[i]),
                        ),
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      PortfolioData.metrics.length,
                      (i) => Expanded(
                        child: StaggeredReveal(
                          index: i,
                          offsetY: 14,
                          child: _MetricBlock(metric: PortfolioData.metrics[i]),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildExperienceSection(BuildContext context) {
    final hPad = EditorialLayout.horizontalPadding(context);
    final isDesktop = EditorialLayout.isDesktop(context);
    final exp = PortfolioData.experience;

    return Container(
      key: _experienceKey,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(hPad, 88, hPad, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: EditorialLayout.maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EditorialSectionHeader(
                index: '01',
                eyebrow: 'EXPERIENCE',
                title: 'Production engineering across real-world apps.',
                description:
                    'Hands-on ownership from architecture and native platform channels to CI/CD and App Store Connect releases.',
              ),
              const SizedBox(height: 36),
              Tilt3DCard(
                maxTilt: 0.032,
                padding: EdgeInsets.all(isDesktop ? 36 : 24),
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 280,
                            child: _buildExperienceMeta(exp),
                          ),
                          Container(
                            width: 1,
                            height: 360,
                            margin: const EdgeInsets.symmetric(horizontal: 32),
                            color: EditorialColors.border,
                          ),
                          Expanded(child: _buildExperienceBullets(exp)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildExperienceMeta(exp),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 22),
                            child: Divider(color: EditorialColors.border),
                          ),
                          _buildExperienceBullets(exp),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExperienceMeta(ExperienceItem exp) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exp.tenure.toUpperCase(),
          style: EditorialTheme.mono(
            size: 11,
            weight: FontWeight.w500,
            color: EditorialColors.accent,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          exp.company,
          style: EditorialTheme.heading(size: 24, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          exp.location,
          style: EditorialTheme.body(size: 14, color: EditorialColors.inkMuted),
        ),
        const SizedBox(height: 24),
        ...exp.roles.map(
          (role) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: role == exp.roles.first
                          ? EditorialColors.accent
                          : EditorialColors.borderStrong,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role.title,
                        style: EditorialTheme.heading(
                          size: 14.5,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        role.period,
                        style: EditorialTheme.mono(
                          size: 10.5,
                          color: EditorialColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: exp.stack
              .map((tag) => _SkillTag(label: tag))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildExperienceBullets(ExperienceItem exp) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'KEY CONTRIBUTIONS',
          style: EditorialTheme.mono(
            size: 10.5,
            color: EditorialColors.inkMuted,
            letterSpacing: 0.12,
          ),
        ),
        const SizedBox(height: 16),
        ...exp.highlights.map(
          (line) => Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    width: 5,
                    height: 1.5,
                    color: EditorialColors.accent,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    line,
                    style: EditorialTheme.body(
                      size: 14.5,
                      color: EditorialColors.inkPrimary,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProjectsSection(BuildContext context) {
    final hPad = EditorialLayout.horizontalPadding(context);
    final isMobile = EditorialLayout.isMobile(context);
    final projects = _filteredProjects;

    return Container(
      key: _workKey,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(hPad, 88, hPad, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: EditorialLayout.maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EditorialSectionHeader(
                index: '02',
                eyebrow: 'SELECTED WORK',
                title: 'Apps shipped to stores & real users.',
                description:
                    'A curated selection of commercial, personal, and freelance Flutter products from my resume.',
                trailing: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _FilterChipPill(
                      label: 'All',
                      selected: _selectedCategory == ProjectCategory.all,
                      onTap: () => setState(
                          () => _selectedCategory = ProjectCategory.all),
                    ),
                    _FilterChipPill(
                      label: 'Production',
                      selected: _selectedCategory == ProjectCategory.production,
                      onTap: () => setState(
                          () => _selectedCategory = ProjectCategory.production),
                    ),
                    _FilterChipPill(
                      label: 'Personal',
                      selected: _selectedCategory == ProjectCategory.personal,
                      onTap: () => setState(
                          () => _selectedCategory = ProjectCategory.personal),
                    ),
                    _FilterChipPill(
                      label: 'Freelance',
                      selected: _selectedCategory == ProjectCategory.freelance,
                      onTap: () => setState(
                          () => _selectedCategory = ProjectCategory.freelance),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = isMobile ? 1 : 2;
                  const spacing = 22.0;
                  final cardWidth = crossAxisCount == 1
                      ? constraints.maxWidth
                      : (constraints.maxWidth - spacing) / 2;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: List.generate(
                      projects.length,
                      (i) {
                        final project = projects[i];
                        return SizedBox(
                          width: cardWidth,
                          child: StaggeredReveal(
                            key: ValueKey('${_selectedCategory.name}-${project.index}'),
                            index: i,
                            baseDelay: const Duration(milliseconds: 50),
                            offsetY: 16,
                            child: _ProjectCard(project: project),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkillsSection(BuildContext context) {
    final hPad = EditorialLayout.horizontalPadding(context);
    final isDesktop = EditorialLayout.isDesktop(context);
    final isMobile = EditorialLayout.isMobile(context);

    return Container(
      key: _skillsKey,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(hPad, 88, hPad, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: EditorialLayout.maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EditorialSectionHeader(
                index: '03',
                eyebrow: 'CAPABILITIES',
                title: 'Technical stack & engineering craft.',
                description:
                    'Tools, frameworks, and architectural patterns used day-to-day in production.',
              ),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = isDesktop ? 3 : (isMobile ? 1 : 2);
                  const spacing = 18.0;
                  final cardWidth = cols == 1
                      ? constraints.maxWidth
                      : (constraints.maxWidth - spacing * (cols - 1)) / cols;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: List.generate(
                      PortfolioData.skillGroups.length,
                      (i) {
                        final group = PortfolioData.skillGroups[i];
                        return SizedBox(
                          width: cardWidth,
                          child: StaggeredReveal(
                            index: i,
                            baseDelay: const Duration(milliseconds: 45),
                            offsetY: 14,
                            child: Tilt3DCard(
                              maxTilt: 0.055,
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    group.index,
                                    style: EditorialTheme.mono(
                                      size: 11,
                                      color: EditorialColors.accent,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    group.title,
                                    style: EditorialTheme.heading(
                                      size: 17,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 7,
                                    children: group.skills
                                        .map((s) => _SkillTag(label: s))
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEducationSection(BuildContext context) {
    final hPad = EditorialLayout.horizontalPadding(context);

    return Container(
      key: _educationKey,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(hPad, 88, hPad, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: EditorialLayout.maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EditorialSectionHeader(
                index: '04',
                eyebrow: 'EDUCATION',
                title: 'Academic background.',
              ),
              const SizedBox(height: 32),
              ...PortfolioData.education.map(
                (item) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: EditorialColors.border),
                    ),
                  ),
                  child: MediaQuery.sizeOf(context).width < 860
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.period,
                              style: EditorialTheme.mono(
                                size: 11.5,
                                color: EditorialColors.accent,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.degree,
                              style: EditorialTheme.heading(size: 18),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.institution}  ·  ${item.note}',
                              style: EditorialTheme.body(size: 14),
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 190,
                              child: Text(
                                item.period,
                                style: EditorialTheme.mono(
                                  size: 12,
                                  color: EditorialColors.accent,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.degree,
                                    style: EditorialTheme.heading(size: 20),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    item.institution,
                                    style: EditorialTheme.body(
                                      size: 14.5,
                                      color: EditorialColors.inkPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Flexible(
                              child: Text(
                                item.note,
                                textAlign: TextAlign.right,
                                style: EditorialTheme.body(
                                  size: 13.5,
                                  color: EditorialColors.inkMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const Divider(color: EditorialColors.border, height: 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactFooter(BuildContext context) {
    final hPad = EditorialLayout.horizontalPadding(context);
    final isDesktop = EditorialLayout.isDesktop(context);

    return Container(
      key: _contactKey,
      width: double.infinity,
      margin: const EdgeInsets.only(top: 72),
      padding: EdgeInsets.fromLTRB(hPad, 72, hPad, 40),
      decoration: const BoxDecoration(
        color: Color(0xFF060709),
        border: Border(
          top: BorderSide(color: EditorialColors.border),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: EditorialLayout.maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '05 / GET IN TOUCH',
                style: EditorialTheme.mono(
                  size: 11,
                  color: Colors.white60,
                  letterSpacing: 0.14,
                ),
              ),
              const SizedBox(height: 18),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Text(
                  'Open to Flutter engineering roles and high-impact mobile products.',
                  style: EditorialTheme.display(
                    size: isDesktop ? 44 : 30,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _DarkFooterButton(
                    label: PortfolioData.email,
                    icon: Icons.mail_outline_rounded,
                    filled: true,
                    onTap: () => openExternalUrl(PortfolioData.emailUrl),
                  ),
                  _DarkFooterButton(
                    label: 'Download Resume',
                    icon: Icons.download_rounded,
                    filled: false,
                    onTap: downloadResume,
                  ),
                  _DarkFooterButton(
                    label: PortfolioData.phoneDisplay,
                    icon: Icons.phone_outlined,
                    filled: false,
                    onTap: () => openExternalUrl(PortfolioData.whatsappUrl),
                  ),
                ],
              ),
              const SizedBox(height: 56),
              const Divider(color: Colors.white12, height: 1),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 24,
                runSpacing: 12,
                children: [
                  Text(
                    '© 2026 ${PortfolioData.name}  ·  ${PortfolioData.location}',
                    style: EditorialTheme.mono(
                      size: 11,
                      color: Colors.white54,
                      letterSpacing: 0.04,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _FooterMiniLink(
                        label: 'GitHub',
                        onTap: () => openExternalUrl(PortfolioData.githubUrl),
                      ),
                      const SizedBox(width: 20),
                      _FooterMiniLink(
                        label: 'LinkedIn',
                        onTap: () => openExternalUrl(PortfolioData.linkedinUrl),
                      ),
                      const SizedBox(width: 20),
                      _FooterMiniLink(
                        label: 'Back to top ↑',
                        onTap: () => _scrollTo(_heroKey),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final PortfolioProject project;

  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    return Tilt3DCard(
      maxTilt: 0.055,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Text(
                  '${project.index}  ·  ${project.categoryLabel.toUpperCase()}',
                  style: EditorialTheme.mono(
                    size: 10.5,
                    color: EditorialColors.inkMuted,
                    letterSpacing: 0.1,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: project.isLiveStore
                        ? EditorialColors.statusLiveBg
                        : EditorialColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    project.statusLabel,
                    style: EditorialTheme.mono(
                      size: 10,
                      weight: FontWeight.w500,
                      color: project.isLiveStore
                          ? EditorialColors.statusLive
                          : EditorialColors.inkSecondary,
                      letterSpacing: 0.02,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            project.title,
            style: EditorialTheme.heading(size: 20, weight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            project.subtitle,
            style: EditorialTheme.body(
              size: 13.5,
              color: EditorialColors.accent,
              weight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            project.summary,
            style: EditorialTheme.body(size: 14, height: 1.58),
          ),
          const SizedBox(height: 14),
          ...project.highlights.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7.5),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: EditorialColors.inkMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      h,
                      style: EditorialTheme.body(
                        size: 13.2,
                        color: EditorialColors.inkSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: project.tech.map((t) => _SkillTag(label: t)).toList(),
          ),
        ],
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  final ImpactMetric metric;

  const _MetricBlock({required this.metric});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metric.value,
            style: EditorialTheme.display(
              size: 32,
              weight: FontWeight.w700,
              letterSpacing: -0.03,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            metric.label,
            style: EditorialTheme.heading(
              size: 13.5,
              weight: FontWeight.w600,
              color: EditorialColors.inkPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            metric.detail,
            style: EditorialTheme.body(
              size: 12.2,
              color: EditorialColors.inkMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillTag extends StatelessWidget {
  final String label;

  const _SkillTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: EditorialColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: EditorialColors.chrome.withValues(alpha: 0.22),
          width: 0.8,
        ),
      ),
      child: Text(
        label,
        style: EditorialTheme.mono(
          size: 10.5,
          weight: FontWeight.w500,
          color: EditorialColors.chrome,
          letterSpacing: 0.01,
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? EditorialColors.accent
                : EditorialColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? EditorialColors.accent
                  : EditorialColors.border,
            ),
          ),
          child: Text(
            label,
            style: EditorialTheme.mono(
              size: 11,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? const Color(0xFF061318)
                  : EditorialColors.inkSecondary,
              letterSpacing: 0.03,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _NavLink({required this.label, required this.onTap});

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            widget.label,
            style: EditorialTheme.body(
              size: 13.5,
              weight: _hovered ? FontWeight.w600 : FontWeight.w500,
              color: _hovered
                  ? EditorialColors.accent
                  : EditorialColors.inkSecondary,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _DrawerItem(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Text(
          label,
          style: EditorialTheme.heading(size: 18, weight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _EditorialButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final bool compact;
  final bool fullWidth;
  final VoidCallback onTap;

  const _EditorialButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
    this.compact = false,
    this.fullWidth = false,
  });

  @override
  State<_EditorialButton> createState() => _EditorialButtonState();
}

class _EditorialButtonState extends State<_EditorialButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isPrimary
        ? (_hovered ? const Color(0xFF67E8F9) : EditorialColors.accent)
        : (_hovered ? EditorialColors.surfaceElevated : EditorialColors.surfaceSubtle);
    final fg = widget.isPrimary
        ? const Color(0xFF061318)
        : EditorialColors.inkPrimary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: widget.fullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 14 : 20,
            vertical: widget.compact ? 9 : 13,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: widget.isPrimary
                ? null
                : Border.all(
                    color: _hovered
                        ? EditorialColors.borderStrong
                        : EditorialColors.border,
                  ),
            boxShadow: widget.isPrimary && _hovered
                ? [
                    BoxShadow(
                      color: EditorialColors.accent.withValues(alpha: 0.30),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize:
                widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.label,
                style: EditorialTheme.heading(
                  size: widget.compact ? 12.5 : 13.5,
                  weight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const SizedBox(width: 7),
              Icon(widget.icon, size: widget.compact ? 15 : 16, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextSocialLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _TextSocialLink({required this.label, required this.onTap});

  @override
  State<_TextSocialLink> createState() => _TextSocialLinkState();
}

class _TextSocialLinkState extends State<_TextSocialLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Text(
          '${widget.label} ↗',
          style: EditorialTheme.mono(
            size: 11.5,
            weight: FontWeight.w500,
            color: _hovered
                ? EditorialColors.accent
                : EditorialColors.inkSecondary,
            letterSpacing: 0.03,
          ).copyWith(
            decoration: _hovered
                ? TextDecoration.underline
                : TextDecoration.none,
          ),
        ),
      ),
    );
  }
}

class _DarkFooterButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _DarkFooterButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  State<_DarkFooterButton> createState() => _DarkFooterButtonState();
}

class _DarkFooterButtonState extends State<_DarkFooterButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.filled
        ? (_hovered ? const Color(0xFF67E8F9) : EditorialColors.accent)
        : (_hovered ? Colors.white10 : Colors.transparent);
    final fg = widget.filled
        ? const Color(0xFF061318)
        : EditorialColors.inkPrimary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: widget.filled
                ? null
                : Border.all(color: EditorialColors.borderStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 16, color: fg),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: EditorialTheme.heading(
                  size: 13.5,
                  weight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterMiniLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterMiniLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Text(
          label,
          style: EditorialTheme.mono(
            size: 11,
            color: Colors.white70,
            letterSpacing: 0.04,
          ),
        ),
      ),
    );
  }
}
