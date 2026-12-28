/// A label of the cooperative's products the app knows.
enum ProductLabel {
  organic,
  local;

  /// The labels among the API's [codes]; those of a newer server are ignored.
  static Set<ProductLabel> parse(Iterable<Object?> codes) => {
    for (final label in values)
      if (codes.contains(label.name)) label,
  };
}
