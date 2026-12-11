enum ProjectStatus {
  emAndamento(label: 'Em andamento'),
  finalizado(label: 'Finalizado'),
  // no fim: o Isar guarda a posição do enum
  pausado(label: 'Pausado');

  final String label;
  const ProjectStatus({required this.label});
}
