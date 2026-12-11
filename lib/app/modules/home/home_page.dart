import 'package:asuka/asuka.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/services/auth/auth_service.dart';
import 'package:timer/app/modules/home/widgets/Header_project_menu.dart';
import 'package:timer/app/modules/home/widgets/controller/home_controller.dart';
import 'package:timer/app/modules/home/widgets/project_title.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});

  final HomeController controller;
  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeController, HomeState>(
      bloc: controller,
      listener: (context, state) {
        if (state.status == HomeStatus.failure) {
          AsukaSnackbar.alert('Erro ao buscar projetos');
        }
      },
      child: Scaffold(
        drawer: const _UserDrawer(),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              const SliverAppBar(
                title: Text('Projetos'),
                expandedHeight: 100,
                toolbarHeight: 100,
                centerTitle: true,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(15),
                  ),
                ),
              ),
              SliverPersistentHeader(
                delegate: HeaderProjectMenu(controller: controller),
                pinned: true,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                  child: Row(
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
                      BlocSelector<HomeController, HomeState, ProjectSort>(
                        bloc: controller,
                        selector: (state) => state.sort,
                        builder: (context, sort) =>
                            PopupMenuButton<ProjectSort>(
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
                ),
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
              BlocSelector<HomeController, HomeState, bool>(
                bloc: controller,
                selector: (state) => state.status == HomeStatus.loading,
                builder: (context, showLoading) {
                  return SliverVisibility(
                    visible: showLoading,
                    sliver: const SliverToBoxAdapter(
                      child: SizedBox(
                        height: 50,
                        child: Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                      ),
                    ),
                  );
                },
              ),
              BlocBuilder<HomeController, HomeState>(
                bloc: controller,
                builder: (context, state) {
                  final projects = state.visibleProjects;
                  if (projects.isEmpty && state.status == HomeStatus.complete) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            state.projects.isNotEmpty
                                ? 'Nenhum projeto encontrado.'
                                : switch (state.projectFilter) {
                                    ProjectStatus.emAndamento =>
                                      'Nenhum projeto em andamento.\n'
                                          'Toque em "Novo Projeto" para começar.',
                                    ProjectStatus.finalizado =>
                                      'Nenhum projeto finalizado ainda.',
                                    ProjectStatus.pausado =>
                                      'Nenhum projeto pausado.',
                                  },
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    );
                  }
                  return SliverList(
                      delegate: SliverChildListDelegate(projects
                          .map(
                            (project) => ProjectTitle(projectModel: project),
                          )
                          .toList()));
                },
              )
            ],
          ),
        ),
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
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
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
    final color = Theme.of(context).primaryColor;
    return Card(
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      child: ListTile(
        leading: Icon(running ? Icons.timer : Icons.history, color: color),
        title: Text(running ? 'Cronômetro rodando' : 'Continuar de onde parou'),
        subtitle: Text('${last.task.name} · ${last.project.name}',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          tooltip: running ? 'Parar' : 'Continuar',
          icon: Icon(running ? Icons.stop : Icons.play_arrow, color: color),
          onPressed: controller.toggleLast,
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
