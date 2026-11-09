enum ActivityStatus {
  planned('Planejado'),
  inProgress('Executando'),
  done('Feito');

  const ActivityStatus(this.label);

  final String label;
}
