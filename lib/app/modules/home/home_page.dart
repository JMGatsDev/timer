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
                  final projects = state.projects;
                  if (projects.isEmpty && state.status == HomeStatus.complete) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            state.projectFilter == ProjectStatus.emAndamento
                                ? 'Nenhum projeto em andamento.\n'
                                    'Toque em "Novo Projeto" para começar.'
                                : 'Nenhum projeto finalizado ainda.',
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
