/// A cooperative offered by name at first launch.
class KnownCooperative {
  const KnownCooperative({required this.name, required this.address, this.logo});

  final String name;

  /// Origin of its server, without trailing slash.
  final String address;

  /// Asset path of its logo, if any (see `assets/cooperatives/`).
  final String? logo;
}

/// The cooperatives known to run a compatible server, in alphabetical order.
const knownCooperatives = [
  KnownCooperative(
    name: 'Le Chaudron Coop',
    address: 'https://assistant.lechaudroncoop.fr',
    logo: 'assets/cooperatives/le_chaudron_coop.png',
  ),
];
