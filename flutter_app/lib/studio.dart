import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api.dart';

class StudioHome extends StatefulWidget {
  final StudioApi api;
  final Map<String, dynamic> user;
  final VoidCallback onSignOut;
  final VoidCallback onToggleTheme;
  const StudioHome({
    super.key,
    required this.api,
    required this.user,
    required this.onSignOut,
    required this.onToggleTheme,
  });
  @override
  State<StudioHome> createState() => _StudioHomeState();
}

class _StudioHomeState extends State<StudioHome> {
  int selected = 0;
  static const labels = ['Dashboard', 'History', 'Schedule', 'Settings'];
  static const icons = [
    Icons.dashboard_outlined,
    Icons.video_library_outlined,
    Icons.schedule,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        api: widget.api,
        onSettings: () => setState(() => selected = 3),
      ),
      HistoryPage(api: widget.api),
      SchedulePage(api: widget.api),
      SettingsPage(api: widget.api, user: widget.user),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 850;
        final content = KeyedSubtree(
          key: ValueKey(selected),
          child: pages[selected],
        );
        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.movie_creation_outlined),
                SizedBox(width: 10),
                Text('AutoShorts'),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Toggle dark / light mode',
                onPressed: widget.onToggleTheme,
                icon: Icon(
                  Theme.of(context).brightness == Brightness.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'signout') widget.onSignOut();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    enabled: false,
                    child: Text(widget.user['name']?.toString() ?? 'Account'),
                  ),
                  const PopupMenuItem(
                    value: 'signout',
                    child: Text('Sign out'),
                  ),
                ],
              ),
            ],
          ),
          body: SafeArea(
            child: Row(
              children: [
                if (wide) ...[
                  NavigationRail(
                    selectedIndex: selected,
                    onDestinationSelected: (i) => setState(() => selected = i),
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (int i = 0; i < labels.length; i++)
                        NavigationRailDestination(
                          icon: Icon(icons[i]),
                          label: Text(labels[i]),
                        ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                ],
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: content,
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: selected,
                  onDestinationSelected: (i) => setState(() => selected = i),
                  destinations: [
                    for (int i = 0; i < labels.length; i++)
                      NavigationDestination(
                        icon: Icon(icons[i]),
                        label: labels[i],
                      ),
                  ],
                ),
        );
      },
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class PageHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  const PageHeading(this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}

class DashboardPage extends StatefulWidget {
  final StudioApi api;
  final VoidCallback onSettings;
  const DashboardPage({super.key, required this.api, required this.onSettings});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<dynamic> data = widget.api.request('GET', '/dashboard');
  bool busy = false;
  void refresh() =>
      setState(() => data = widget.api.request('GET', '/dashboard'));

  Future<void> generate() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate a video?'),
        content: const Text(
          'This starts a new video generation job on the server.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Generate'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      await widget.api.request('POST', '/jobs/trigger', {});
      if (mounted) {
        showMessage(context, 'Video generation started.');
        refresh();
      }
    } catch (e) {
      if (mounted) showMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<dynamic>(
    future: data,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return ErrorPanel(message: snapshot.error.toString(), retry: refresh);
      }
      final stats = Map<String, dynamic>.from(snapshot.data as Map);
      final jobs = (stats['recent_jobs'] as List? ?? []).cast<Map>();
      final cards = [
        ('Total videos', 'total_videos', Icons.movie_outlined),
        ('Uploaded', 'uploaded_videos', Icons.check_circle_outline),
        ('Failed', 'failed_videos', Icons.error_outline),
        ('In progress', 'pending_videos', Icons.hourglass_empty),
      ];
      return RefreshIndicator(
        onRefresh: () async {
          refresh();
          await data;
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            PageHeading('Dashboard', 'Your AutoShorts automation overview'),
            LayoutBuilder(
              builder: (context, box) {
                final width =
                    (box.maxWidth - 12) / (box.maxWidth >= 680 ? 4 : 2) -
                    (box.maxWidth >= 680 ? 6 : 0);
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final card in cards)
                      SizedBox(
                        width: width,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  card.$3,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '${stats[card.$2] ?? 0}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(card.$1),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_outlined),
                title: const Text('Next scheduled video'),
                subtitle: Text(
                  stats['next_scheduled']?.toString() ?? 'No active schedule',
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: busy
                  ? null
                  : stats['channel_connected'] == true
                  ? generate
                  : widget.onSettings,
              icon: const Icon(Icons.play_arrow),
              label: Text(
                stats['channel_connected'] == true
                    ? 'Generate video now'
                    : 'Connect YouTube channel',
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Recent videos',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: refresh,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                ),
              ],
            ),
            if (jobs.isEmpty) const Text('No videos yet.'),
            for (final job in jobs)
              JobTile(job: job, api: widget.api, onChanged: refresh),
          ],
        ),
      );
    },
  );
}

class ErrorPanel extends StatelessWidget {
  final String message;
  final VoidCallback retry;
  const ErrorPanel({super.key, required this.message, required this.retry});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 36),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: retry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}

class JobTile extends StatelessWidget {
  final Map job;
  final StudioApi api;
  final VoidCallback onChanged;
  const JobTile({
    super.key,
    required this.job,
    required this.api,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final status = job['status']?.toString() ?? 'unknown';
    final link = job['youtube_url']?.toString();
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.movie_outlined)),
        title: Text(
          job['title']?.toString() ??
              job['topic']?.toString() ??
              'Untitled video',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('$status · ${job['yt_views'] ?? 0} views'),
        trailing: link != null && link.isNotEmpty
            ? IconButton(
                tooltip: 'Open video',
                icon: const Icon(Icons.open_in_new),
                onPressed: () async {
                  final uri = Uri.tryParse(link);
                  if (uri != null) {
                    final opened = await launchUrl(
                      uri,
                      mode: LaunchMode.externalApplication,
                    );
                    if (!opened && context.mounted) {
                      showMessage(context, 'Could not open video.');
                    }
                  }
                },
              )
            : null,
      ),
    );
  }
}

class HistoryPage extends StatefulWidget {
  final StudioApi api;
  const HistoryPage({super.key, required this.api});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map> jobs = [];
  bool loading = true;
  bool more = true;
  String? error;
  int page = 1;
  @override
  void initState() {
    super.initState();
    load(reset: true);
  }

  Future<void> load({bool reset = false}) async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await widget.api.request(
        'GET',
        '/jobs?page=${reset ? 1 : page}&page_size=20',
      ) as List;
      if (!mounted) return;
      setState(() {
        if (reset) {
          jobs = [];
          page = 1;
        }
        jobs.addAll(result.cast<Map>());
        more = result.length == 20;
        page++;
      });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading && jobs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && jobs.isEmpty) {
      return ErrorPanel(message: error!, retry: () => load(reset: true));
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageHeading('Video history', 'Browse your recent video jobs'),
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            onPressed: loading ? null : () => load(reset: true),
            icon: const Icon(Icons.refresh),
          ),
        ),
        if (jobs.isEmpty) const Text('No videos found.'),
        for (final job in jobs)
          JobTile(
            job: job,
            api: widget.api,
            onChanged: () => load(reset: true),
          ),
        if (error != null) Text(error!),
        if (more)
          TextButton(
            onPressed: loading ? null : () => load(),
            child: const Text('Load more'),
          ),
      ],
    );
  }
}

class SchedulePage extends StatefulWidget {
  final StudioApi api;
  const SchedulePage({super.key, required this.api});
  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final count = TextEditingController();
  bool active = true;
  bool loading = true;
  bool saving = false;
  String start = '09:00';
  String end = '23:00';
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    count.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await widget.api.request('GET', '/schedule') as Map;
      if (!mounted) return;
      setState(() {
        count.text = (data['videos_per_day'] ?? 3).toString();
        start = data['start_time']?.toString() ?? '09:00';
        end = data['end_time']?.toString() ?? '23:00';
        active = data['is_active'] == true;
      });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> pickTime(bool isStart) async {
    final parts = (isStart ? start : end).split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 9,
      minute: int.tryParse(parts.last) ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (isStart) {
        start = value;
      } else {
        end = value;
      }
    });
  }

  Future<void> save() async {
    final n = int.tryParse(count.text);
    if (n == null || n < 1 || n > 100 || start.compareTo(end) > 0) {
      showMessage(
        context,
        'Enter 1–100 videos and an end time after the start.',
      );
      return;
    }
    setState(() => saving = true);
    try {
      await widget.api.request('PUT', '/schedule', {
        'videos_per_day': n,
        'start_time': start,
        'end_time': end,
        'timezone': 'UTC',
        'is_active': active,
      });
      if (mounted) showMessage(context, 'Schedule saved.');
    } catch (e) {
      if (mounted) showMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) return ErrorPanel(message: error!, retry: load);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageHeading(
          'Schedule',
          'Set your daily publishing window in UTC',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Automatic scheduling'),
                  value: active,
                  onChanged: (v) => setState(() => active = v),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: count,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Videos per day',
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Start time UTC'),
                  trailing: TextButton(
                    onPressed: () => pickTime(true),
                    child: Text(start),
                  ),
                ),
                ListTile(
                  title: const Text('End time UTC'),
                  trailing: TextButton(
                    onPressed: () => pickTime(false),
                    child: Text(end),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: saving ? null : save,
                  child: const Text('Save schedule'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SettingsPage extends StatefulWidget {
  final StudioApi api;
  final Map<String, dynamic> user;
  const SettingsPage({super.key, required this.api, required this.user});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final name = TextEditingController(
    text: widget.user['name']?.toString(),
  );
  late final niche = TextEditingController(
    text: widget.user['channel_niche']?.toString(),
  );
  late String language =
      widget.user['default_language']?.toString() ?? 'English';
  late String gender = widget.user['default_gender']?.toString() ?? 'female';
  late String privacy = widget.user['default_privacy']?.toString() ?? 'private';
  bool busy = false;
  late Future<dynamic> channels = widget.api.request('GET', '/channels');
  @override
  void dispose() {
    name.dispose();
    niche.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (name.text.trim().length < 2) {
      showMessage(context, 'Enter a valid name.');
      return;
    }
    setState(() => busy = true);
    try {
      final data = await widget.api.request('PUT', '/auth/me', {
        'name': name.text.trim(),
        'channel_niche': niche.text.trim(),
        'default_language': language,
        'default_gender': gender,
        'default_privacy': privacy,
      });
      widget.user.addAll(Map<String, dynamic>.from(data as Map));
      if (mounted) showMessage(context, 'Settings saved.');
    } catch (e) {
      if (mounted) showMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> connect() async {
    setState(() => busy = true);
    try {
      final data =
          await widget.api.request('GET', '/channels/oauth-url') as Map;
      final uri = Uri.tryParse(data['oauth_url']?.toString() ?? '');
      if (uri == null ||
          !uri.hasScheme ||
          !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw const ApiError('Could not open the connection page.');
      }
    } catch (e) {
      if (mounted) showMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget choice(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> change,
  ) {
    final values = options.contains(value) ? options : [...options, value];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final v in values) DropdownMenuItem(value: v, child: Text(v)),
        ],
        onChanged: change,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const PageHeading('Settings', 'Manage your studio profile and channel'),
      TextField(
        controller: name,
        decoration: const InputDecoration(labelText: 'Name'),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: niche,
        decoration: const InputDecoration(labelText: 'Channel niche'),
      ),
      TextButton(
        onPressed: () => niche.text = 'Game stories | Original life-simulator comedy adventures and surprising character stories',
        child: const Text('Use Sheru game-story series'),
      ),
      const SizedBox(height: 16),
      choice('Language', language, [
        'English',
        'Urdu',
        'Hindi',
        'Spanish',
        'French',
        'German',
      ], (v) => setState(() => language = v ?? language)),
      choice('Voice', gender, [
        'female',
        'male',
      ], (v) => setState(() => gender = v ?? gender)),
      choice('Video privacy', privacy, [
        'private',
        'unlisted',
        'public',
      ], (v) => setState(() => privacy = v ?? privacy)),
      FilledButton(
        onPressed: busy ? null : save,
        child: const Text('Save settings'),
      ),
      const SizedBox(height: 24),
      Text('YouTube channels', style: Theme.of(context).textTheme.titleLarge),
      FutureBuilder<dynamic>(
        future: channels,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LinearProgressIndicator();
          }
          if (snapshot.hasError) {
            return TextButton(
              onPressed: () => setState(() {
                channels = widget.api.request('GET', '/channels');
              }),
              child: const Text('Retry loading channels'),
            );
          }
          final items = snapshot.data as List? ?? [];
          return Column(
            children: [
              if (items.isEmpty) const Text('No channels connected.'),
              for (final item in items.whereType<Map>())
                ListTile(
                  leading: const Icon(Icons.smart_display_outlined),
                  title: Text(
                    item['channel_name']?.toString() ?? 'YouTube channel',
                  ),
                ),
            ],
          );
        },
      ),
      OutlinedButton.icon(
        onPressed: busy ? null : connect,
        icon: const Icon(Icons.open_in_new),
        label: const Text('Connect YouTube'),
      ),
      TextButton(
        onPressed: () => setState(() {
          channels = widget.api.request('GET', '/channels');
        }),
        child: const Text('Refresh channels'),
      ),
    ],
  );
}
