import 'package:material_ui/material_ui.dart';

class WelcomePage extends StatefulWidget {
  final VoidCallback onStart;
  final VoidCallback onToggleTheme;
  final bool dark;
  const WelcomePage({
    super.key,
    required this.onStart,
    required this.onToggleTheme,
    required this.dark,
  });
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final scroll = ScrollController();
  final features = GlobalKey();
  final workflow = GlobalKey();
  int selected = 0;
  bool get dark => widget.dark;
  static const purple = Color(0xff7c3aed);
  static const steps = [
    (
      Icons.trending_up,
      'Discover Trends',
      '7 live sources scanned automatically',
    ),
    (
      Icons.auto_awesome,
      'Gemini AI Scripting',
      'Scored, researched & deduplicated',
    ),
    (
      Icons.mic_none,
      'Voice & Stock Clips',
      'Word-synced TTS + unique Pexels clips',
    ),
    (
      Icons.play_circle_outline,
      'Render & Auto-Upload',
      'FFmpeg + YouTube Data API',
    ),
  ];
  static const items = [
    (
      Icons.public,
      'Multi-Source Trend Radar',
      'Pulls signals from Google Trends, YouTube, GDELT, Reddit, Hacker News and science and tech RSS feeds.',
    ),
    (
      Icons.memory,
      'Gemini AI Topic & SEO Engine',
      'Researches facts, aligns topics to your niche and creates hooks, scripts, descriptions and headlines.',
    ),
    (
      Icons.mic_none,
      'Word-Synced Captions & Edge-TTS',
      'Word-boundary timestamps produce synced captions across multiple narration languages.',
    ),
    (
      Icons.movie_outlined,
      'No-Repeat Stock Video Ledger',
      'Finds portrait clips from Pexels and Pixabay and tracks footage used in uploads.',
    ),
    (
      Icons.calendar_month,
      '24/7 UTC Scheduler & Recovery',
      'Schedule daily Shorts within your chosen UTC publishing window.',
    ),
    (
      Icons.tune,
      'Smart Cleanup',
      'Manage render history and optional cleanup settings.',
    ),
  ];
  void jump(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 350),
        alignment: .08,
      );
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Widget box(Widget child, {Color? color}) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color ?? Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x22777799)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x101e1e50),
          blurRadius: 20,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
  @override
  Widget build(BuildContext context) {
    final ink = dark ? Colors.white : const Color(0xff17171f);
    final surface = dark ? const Color(0xff1e1e28) : Colors.white;
    final muted = dark ? const Color(0xffb9b9cb) : const Color(0xff55556b);
    final gradient = dark
        ? [const Color(0xff171728), const Color(0xff10101a)]
        : [const Color(0xffe8e1f6), const Color(0xffdce7f2)];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: dark ? const Color(0xff111118) : const Color(0xfff0f0f7),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: LayoutBuilder(
                    builder: (context, c) => Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        const Icon(
                          Icons.movie_creation,
                          color: purple,
                          size: 30,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'AutoShorts',
                          style: TextStyle(
                            color: purple,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        if (c.maxWidth > 580) ...[
                          IconButton(
                            onPressed: widget.onToggleTheme,
                            icon: Icon(
                              dark
                                  ? Icons.light_mode
                                  : Icons.dark_mode_outlined,
                            ),
                          ),
                          const VerticalDivider(width: 24),
                          TextButton(
                            onPressed: () => jump(features),
                            child: const Text('Features'),
                          ),
                          TextButton(
                            onPressed: () => jump(workflow),
                            child: const Text('How It Works'),
                          ),
                        ],
                        if (c.maxWidth <= 580)
                          PopupMenuButton<String>(
                            onSelected: (v) {
                              if (v == 'features') {
                                jump(features);
                              } else if (v == 'how') {
                                jump(workflow);
                              } else {
                                widget.onToggleTheme();
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'features',
                                child: Text('Features'),
                              ),
                              PopupMenuItem(
                                value: 'how',
                                child: Text('How It Works'),
                              ),
                              PopupMenuItem(
                                value: 'theme',
                                child: Text('Toggle theme'),
                              ),
                            ],
                          ),
                        FilledButton(
                          onPressed: widget.onStart,
                          child: Text(
                            c.maxWidth > 580
                                ? 'Login to Dashboard  →'
                                : 'Login',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scroll,
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: gradient),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 64,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1180),
                          child: LayoutBuilder(
                            builder: (context, c) {
                              final wide = c.maxWidth >= 850;
                              final copy = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x227c3aed),
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: const Text(
                                      'ϟ  Automated AI YouTube Shorts Studio',
                                      style: TextStyle(
                                        color: purple,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Turn Live Trends into ',
                                          style: TextStyle(color: ink),
                                        ),
                                        const TextSpan(
                                          text: 'Published Shorts',
                                          style: TextStyle(color: purple),
                                        ),
                                        TextSpan(
                                          text: ' on Autopilot',
                                          style: TextStyle(color: ink),
                                        ),
                                      ],
                                    ),
                                    style: TextStyle(
                                      fontSize: wide ? 56 : 38,
                                      height: 1.08,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -2,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'AutoShorts Engine discovers worldwide trends, writes original Gemini AI scripts, generates synced Edge-TTS voiceovers, pairs unique stock clips, renders 9:16 videos with FFmpeg, and publishes directly to your YouTube channel.',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 17,
                                      height: 1.6,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: [
                                      FilledButton(
                                        onPressed: widget.onStart,
                                        child: const Text(
                                          'Get Started Free  →',
                                        ),
                                      ),
                                      OutlinedButton(
                                        onPressed: () => jump(workflow),
                                        child: const Text(
                                          '▷  See How It Works',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Wrap(
                                    spacing: 14,
                                    runSpacing: 8,
                                    children: [
                                      for (final s in [
                                        '7+ live trend sources',
                                        '6 narration languages',
                                        'Unique topics and clips',
                                      ])
                                        Text(
                                          '✓  $s',
                                          style: TextStyle(
                                            color: muted,
                                            fontSize: 13,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              );
                              final preview = box(
                                Column(
                                  children: [
                                    const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.more_horiz,
                                            color: Colors.grey,
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            'AutoShorts Pipeline Studio',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            'Automated',
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Divider(height: 24),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(22),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xff362063),
                                            Color(0xff10101a),
                                          ],
                                        ),
                                      ),
                                      child: Text(
                                        steps[selected].$2.toUpperCase(),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    for (int i = 0; i < steps.length; i++)
                                      ListTile(
                                        dense: true,
                                        selected: selected == i,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        leading: Icon(
                                          steps[i].$1,
                                          color: purple,
                                        ),
                                        title: Text(
                                          '0${i + 1}. ${steps[i].$2}',
                                        ),
                                        subtitle: Text(steps[i].$3),
                                        onTap: () =>
                                            setState(() => selected = i),
                                      ),
                                  ],
                                ),
                                color: surface,
                              );
                              return wide
                                  ? Row(
                                      children: [
                                        Expanded(child: copy),
                                        const SizedBox(width: 40),
                                        Expanded(child: preview),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        copy,
                                        const SizedBox(height: 28),
                                        preview,
                                      ],
                                    );
                            },
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      color: surface,
                      padding: const EdgeInsets.all(22),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          for (final s in [
                            'POWERED BY',
                            'Google Gemini AI',
                            'YouTube Data API v3',
                            'Microsoft Edge TTS',
                            'Pexels & Pixabay',
                            'FFmpeg Renderer',
                            'Google Trends & RSS',
                          ])
                            Chip(label: Text(s)),
                        ],
                      ),
                    ),
                    section(
                      workflow,
                      'How It Works',
                      'From trending signal to YouTube upload in four automated stages',
                      [for (final s in steps) (s.$1, s.$2, s.$3)],
                      ink,
                      muted,
                      surface,
                    ),
                    section(
                      features,
                      'Features',
                      'Everything you need to run faceless Shorts channels at scale',
                      items,
                      ink,
                      muted,
                      surface,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: FilledButton(
                        onPressed: widget.onStart,
                        child: const Text('Login to Dashboard'),
                      ),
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

  Widget section(
    GlobalKey key,
    String label,
    String title,
    List<(IconData, String, String)> data,
    Color ink,
    Color muted,
    Color surface,
  ) => Container(
    key: key,
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Column(
          children: [
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: purple,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ink,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 28),
            LayoutBuilder(
              builder: (context, c) {
                final count = c.maxWidth > 900
                    ? (data.length == 4 ? 4 : 3)
                    : c.maxWidth > 550
                    ? 2
                    : 1;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final item in data)
                      SizedBox(
                        width: (c.maxWidth - (count - 1) * 16) / count,
                        child: box(
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(item.$1, color: purple, size: 28),
                              const SizedBox(height: 16),
                              Text(
                                item.$2,
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.$3,
                                style: TextStyle(color: muted, height: 1.5),
                              ),
                            ],
                          ),
                          color: surface,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}
