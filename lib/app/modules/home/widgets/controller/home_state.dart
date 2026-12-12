part of 'home_controller.dart';

enum HomeStatus {
  initial,
  loading,
  complete,
  failure;
}

enum ProjectSort {
  recent('Mais recente'),
  name('Nome'),
  deadline('Prazo'),
  hours('Mais horas');

  final String label;
  const ProjectSort(this.label);
}

typedef LastTask = ({ProjectModel project, ProjectTaskModel task});

class HomeState extends Equatable {
  final List<ProjectModel> projects;
  final HomeStatus status;
  final ProjectStatus projectFilter;
  final String query;
  final ProjectSort sort;
  // task para "continuar": a que está rodando ou a última usada
  final LastTask? last;
  // minutos registrados hoje nos projetos em andamento
  final int todayMinutes;

  const HomeState._(
      {required this.projects,
      required this.status,
      required this.projectFilter,
      required this.query,
      required this.sort,
      this.last,
      this.todayMinutes = 0});

  HomeState.initial()
      : this._(
            projects: [],
            projectFilter: ProjectStatus.emAndamento,
            status: HomeStatus.initial,
            query: '',
            sort: ProjectSort.recent);

  /// Projetos filtrados pela busca (nome ou cliente) e ordenados.
  List<ProjectModel> get visibleProjects {
    final q = query.trim().toLowerCase();
    final list = projects
        .where((p) =>
            q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            (p.client ?? '').toLowerCase().contains(q))
        .toList();
    int minutes(ProjectModel p) =>
        p.tasks.fold(0, (total, t) => total + t.duration);
    switch (sort) {
      case ProjectSort.recent:
        list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      case ProjectSort.name:
        list.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case ProjectSort.deadline:
        // sem prazo vai para o fim
        list.sort((a, b) {
          final da = a.deadline, db = b.deadline;
          if (da == null) return db == null ? 0 : 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
      case ProjectSort.hours:
        list.sort((a, b) => minutes(b).compareTo(minutes(a)));
    }
    return list;
  }

  @override
  List<Object?> get props =>
      [projects, status, projectFilter, query, sort, last, todayMinutes];

  HomeState copyWith({
    List<ProjectModel>? projects,
    HomeStatus? status,
    ProjectStatus? projectFilter,
    String? query,
    ProjectSort? sort,
    LastTask? Function()? last,
    int? todayMinutes,
  }) {
    return HomeState._(
      projects: projects ?? this.projects,
      status: status ?? this.status,
      projectFilter: projectFilter ?? this.projectFilter,
      query: query ?? this.query,
      sort: sort ?? this.sort,
      last: last != null ? last() : this.last,
      todayMinutes: todayMinutes ?? this.todayMinutes,
    );
  }
}
