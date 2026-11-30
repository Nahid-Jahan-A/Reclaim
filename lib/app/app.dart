import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/settings/preferences.dart';
import '../features/tasks/board.dart';
import '../features/tasks/detail.dart';
import '../features/tasks/editor.dart';
import '../l10n/strings.dart';
import 'components.dart';
import 'providers.dart';
import 'theme.dart';

const paths = ['/today', '/tasks', '/focus', '/insights', '/settings'];
const icons = [
  Icons.wb_sunny_outlined,
  Icons.checklist,
  Icons.timer_outlined,
  Icons.bar_chart,
  Icons.settings_outlined,
];
List<String> labels(BuildContext context) {
  final s = Strings.of(context);
  return [s.today, s.tasks, s.focus, s.insights, s.settings];
}

class _LaterScreen extends StatelessWidget {
  const _LaterScreen(this.title, this.detail);
  final String title, detail;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Padding(padding: const EdgeInsets.all(20), child: Text(detail)),
  );
}

class _EditorRoute extends ConsumerWidget {
  const _EditorRoute(this.state, {this.create = false});
  final GoRouterState state;
  final bool create;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = state.uri.queryParameters;
    if (create && q['copy'] == null) {
      return TaskEditor(
        initialTitle: state.extra is String ? state.extra! as String : '',
      );
    }
    return ref
        .watch(occurrencesProvider)
        .when(
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => Scaffold(
            body: FailureView(() => ref.invalidate(occurrencesProvider)),
          ),
          data: (rows) {
            final row = rows
                .where(
                  (r) => create
                      ? r.id == q['copy']
                      : r.taskId == state.pathParameters['taskId'] &&
                            (q['occurrence'] == null ||
                                r.id == q['occurrence']),
                )
                .firstOrNull;
            if (row == null) {
              return OccurrenceScreen(q['copy'] ?? q['occurrence'] ?? '');
            }
            return TaskEditor(
              row: row,
              future: q['future'] == 'true',
              duplicate: create,
            );
          },
        );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final done = ref.watch(
    preferenceProvider.select((p) => p.value?.onboardingDone ?? false),
  );
  final router = GoRouter(
    initialLocation: done ? '/today' : '/onboarding',
    redirect: (context, state) => !done && state.uri.path != '/onboarding'
        ? '/onboarding'
        : done && (state.uri.path == '/onboarding' || state.uri.path == '/')
        ? '/today'
        : null,
    onException: (context, state, router) => router.go('/today'),
    routes: [
      GoRoute(path: '/onboarding', builder: (_, _) => const SetupScreen()),
      GoRoute(
        path: '/tasks/new',
        builder: (_, s) => _EditorRoute(s, create: true),
      ),
      GoRoute(path: '/tasks/:taskId/edit', builder: (_, s) => _EditorRoute(s)),
      GoRoute(
        path: '/occurrences/:id',
        builder: (_, s) => OccurrenceScreen(s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/settings/planning',
        builder: (_, _) => const SetupScreen(edit: true),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Scaffold(
          body: shell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) => shell.goBranch(i),
            destinations: [
              for (var i = 0; i < paths.length; i++)
                NavigationDestination(
                  icon: Icon(icons[i]),
                  label: labels(context)[i],
                ),
            ],
          ),
        ),
        branches: [
          for (var i = 0; i < paths.length; i++)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: paths[i],
                  builder: (context, s) => switch (i) {
                    0 => const TaskBoard(today: true),
                    1 => const TaskBoard(),
                    2 => const _LaterScreen(
                      'Focus',
                      'Timed focus sessions are planned for a later release. Open a task to start it without a timer.',
                    ),
                    3 => const _LaterScreen(
                      'Insights',
                      'See Today for your daily task progress. Weekly reviews are planned for a later release.',
                    ),
                    _ => const SettingsScreen(),
                  },
                ),
              ],
            ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class ReclaimApp extends ConsumerStatefulWidget {
  const ReclaimApp({super.key});
  @override
  ConsumerState<ReclaimApp> createState() => _ReclaimState();
}

class _ReclaimState extends ConsumerState<ReclaimApp>
    with WidgetsBindingObserver {
  late Timer ticker;
  String? lastDay;
  bool refreshing = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ticker = Timer.periodic(const Duration(minutes: 1), (_) => refresh(false));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh(true);
  }

  Future<void> refresh(bool resumed) async {
    final repo = ref.read(readyProvider).value;
    if (repo == null || refreshing) return;
    refreshing = true;
    try {
      if (resumed) repo.clock = await deviceClock();
      final day = repo.clock.today.toString();
      if (resumed || lastDay != day) {
        await repo.reconcile();
        lastDay = day;
      }
      if (mounted) ref.read(clockTickProvider.notifier).refresh();
    } catch (_) {
      if (mounted) ref.invalidate(readyProvider);
    } finally {
      refreshing = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = ref.watch(readyProvider);
    final prefs = ready.hasValue ? ref.watch(preferenceProvider) : null;
    if (ready.hasError || prefs?.hasError == true || prefs?.hasValue != true) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: reclaimTheme(Brightness.light),
        darkTheme: reclaimTheme(Brightness.dark),
        home: Scaffold(
          body: ready.hasError || prefs?.hasError == true
              ? FailureView(() {
                  ref.invalidate(readyProvider);
                  ref.invalidate(preferenceProvider);
                })
              : const Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return MaterialApp.router(
      title: 'Reclaim',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: reclaimTheme(Brightness.light),
      darkTheme: reclaimTheme(Brightness.dark),
      themeMode: ThemeMode.values.byName(prefs!.requireValue.themeMode),
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
    );
  }
}
