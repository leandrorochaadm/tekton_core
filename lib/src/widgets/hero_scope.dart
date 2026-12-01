/// Where an item's Hero lives. The same item shown in two places of one route (list, carousel, featured
/// banner) needs a different tag in each, or the transition fails with a duplicate-tag error.
/// The detail screen receives the scope and builds the same tag.
enum HeroScope {
  list('list'),
  carousel('carousel'),
  featured('featured');

  const HeroScope(this.prefix);

  final String prefix;

  String tagFor(Object id) => '$prefix-$id';
}
