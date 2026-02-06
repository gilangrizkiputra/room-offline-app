class DiscoveredHost {
  const DiscoveredHost({
    required this.id,
    required this.name,
    required this.listeners,
    required this.signalPercent,
  });

  final String id;
  final String name;
  final int listeners;
  final int signalPercent;
}
