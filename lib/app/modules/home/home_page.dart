import 'package:asuka/asuka.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/ui/format_duration.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/services/auth/auth_service.dart';
import 'package:timer/app/modules/home/widgets/controller/home_controller.dart';
import 'package:timer/app/modules/home/widgets/project_title.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});

  final HomeController controller;

  Future<void> _newProject() async {
    await Modular.to.pushNamed('/project/register');
    controller.loadProjects();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstName =
        (FirebaseAuth.instance.currentUser?.displayName ?? '').split(' ').first;
    return BlocListener<HomeController, HomeState>(
      bloc: controller,
      listener: (context, state) {
        if (state.status == HomeStatus.failure) {
          AsukaSnackbar.alert('Erro ao buscar projetos').show();
        }
      },
      child: Scaffold(
        drawer: const _UserDrawer(),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _newProject,
          icon: const Icon(Icons.add),
          label: const Text('Novo projeto'),
        ),
        body: RefreshIndicator(
          onRefresh: () async => controller.updateList(),
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                title: BlocSelector<HomeController, HomeState, int>(
                  bloc: controller,
                  selector: (state) => state.todayMinutes,
                  builder: (context, today) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(firstName.isEmpty ? 'Olá!' : 'Olá, $firstName!',
                          style: theme.textTheme.titleLarge),
                      Text(
                        today == 0
                            ? 'Nenhuma hora registrada hoje'
                            : 'Hoje: ${formatMinutes(today)} trabalhadas',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(
                    tooltip: 'Resumo',
                    icon: const Icon(Icons.bar_chart),
                    onPressed: () => Modular.to.pushNamed('/report/'),
                  ),
                ],
              ),
              BlocSelector<HomeController, HomeState, LastTask?>(
                bloc: controller,
                selector: (state) => state.last,
                builder: (context, last) => SliverToBoxAdapter(
                  child: last == null
                      ? const SizedBox.shrink()
                      : _LastTaskCard(last: last, controller: controller),
                ),
              ),
              SliverToBoxAdapter(child: _Filters(controller: controller)),
              BlocBuilder<HomeController, HomeState>(
                bloc: controller,
                builder: (context, state) {
                  if (state.status == HomeStatus.loading ||
                      state.status == HomeStatus.initial) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child:
                            Center(child: CircularProgressIndicator.adaptive()),
                      ),
                    );
                  }
                  final projects = state.visibleProjects;
                  if (projects.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(
                        state: state,
                        onNewProject: _newProject,
                      ),
                    );
                  }
                  return SliverPadding(
                    // espaço para o botão flutuante não cobrir o último card
                    padding: const EdgeInsets.only(bottom: 88),
                    sliver: SliverList.builder(
                      itemCount: projects.length,
                      itemBuilder: (context, i) =>
                          ProjectTitle(projectModel: projects[i]),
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
}

/// Status em botões, busca e ordenação.
class _Filters extends StatelessWidget {
  const _Filters({required this.controller});
  final HomeController controller;

  static const _labels = {
    ProjectStatus.emAndamento: 'Em andamento',
    ProjectStatus.pausado: 'Pausados',
    ProjectStatus.finalizado: 'Finalizados',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Column(
        children: [
          BlocSelector<HomeController, HomeState, ProjectStatus>(
            bloc: controller,
            selector: (state) => state.projectFilter,
            builder: (context, filter) => SizedBox(
              width: double.infinity,
              child: SegmentedButton<ProjectStatus>(
                showSelectedIcon: false,
                segments: [
                  for (final e in _labels.entries)
                    ButtonSegment(value: e.key, label: Text(e.value)),
                ],
                selected: {filter},
                onSelectionChanged: (s) => controller.filter(s.first),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: controller.search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buscar por nome ou cliente',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              BlocSelector<HomeController, HomeState, ProjectSort>(
                bloc: controller,
                selector: (state) => state.sort,
                builder: (context, sort) => PopupMenuButton<ProjectSort>(
                  tooltip: 'Ordenar: ${sort.label}',
                  icon: const Icon(Icons.sort),
                  initialValue: sort,
                  onSelected: controller.sortBy,
                  itemBuilder: (context) => [
                    for (final s in ProjectSort.values)
                      PopupMenuItem(value: s, child: Text(s.label)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.state, required this.onNewProject});
  final HomeState state;
  final VoidCallback onNewProject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final searching = state.projects.isNotEmpty;
    final (icon, title, text) = searching
        ? (Icons.search_off, 'Nada encontrado', 'Tente outro nome ou cliente.')
        : switch (state.projectFilter) {
            ProjectStatus.emAndamento => (
                Icons.rocket_launch_outlined,
                'Nenhum projeto em andamento',
                'Crie um projeto para começar a marcar suas horas.'
              ),
            ProjectStatus.pausado => (
                Icons.pause_circle_outline,
                'Nenhum projeto pausado',
                'Projetos pausados aparecem aqui.'
              ),
            ProjectStatus.finalizado => (
                Icons.task_alt,
                'Nenhum projeto finalizado',
                'Quando você finalizar um projeto, ele aparece aqui.'
              ),
          };
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 96),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(title,
              style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(text,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center),
          if (!searching && state.projectFilter == ProjectStatus.emAndamento)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: FilledButton.icon(
                onPressed: onNewProject,
                icon: const Icon(Icons.add),
                label: const Text('Criar projeto'),
              ),
            ),
        ],
      ),
    );
  }
}

class _UserDrawer extends StatelessWidget {
  const _UserDrawer();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final photo = user?.photoURL;
    final scheme = Theme.of(context).colorScheme;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: scheme.primary),
            accountName: Text(user?.displayName ?? ''),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundImage: photo != null ? NetworkImage(photo) : null,
              child: photo == null ? const Icon(Icons.person) : null,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Resumo'),
            onTap: () {
              Navigator.pop(context);
              Modular.to.pushNamed('/report/');
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configurações'),
            onTap: () {
              Navigator.pop(context);
              Modular.to.pushNamed('/settings/');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sair'),
            // a splash escuta authStateChanges e leva para o /login
            onTap: () => Modular.get<AuthService>().singOut(),
          ),
        ],
      ),
    );
  }
}

/// Atalho para retomar (ou parar) a última task usada.
class _LastTaskCard extends StatelessWidget {
  const _LastTaskCard({required this.last, required this.controller});
  final LastTask last;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final running = last.task.startedAt != null;
    final scheme = Theme.of(context).colorScheme;
    final bg = running ? scheme.primaryContainer : scheme.secondaryContainer;
    final fg =
        running ? scheme.onPrimaryContainer : scheme.onSecondaryContainer;
    return Card(
      color: bg,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        leading: Icon(running ? Icons.timer : Icons.history, color: fg),
        title: Text(
          running ? 'Cronômetro rodando' : 'Continuar de onde parou',
          style: TextStyle(color: fg, fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${last.task.name} · ${last.project.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: fg)),
        trailing: IconButton.filled(
          tooltip: running ? 'Parar' : 'Continuar',
          // o ListTile pinta ícones do trailing; força o contraste do botão
          style: IconButton.styleFrom(
            backgroundColor: running ? scheme.error : scheme.primary,
            foregroundColor: running ? scheme.onError : scheme.onPrimary,
          ),
          icon: Icon(running ? Icons.stop : Icons.play_arrow),
          onPressed: () {
            HapticFeedback.mediumImpact();
            controller.toggleLast();
          },
        ),
        onTap: () async {
          await Modular.to
              .pushNamed('/project/detail', arguments: last.project);
          controller.updateList();
        },
      ),
    );
  }
}
