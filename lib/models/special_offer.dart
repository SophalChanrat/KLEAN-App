/// A promotion prepared for display. Carries no Flutter types — the card maps
/// [paletteIndex] to its own colours, so the view model stays free of
/// presentation.
class SpecialOffer {
  const SpecialOffer({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.details,
    required this.paletteIndex,
    this.imageUrl,
    this.restaurantId,
    this.menuItemId,
  });

  final String title;
  final String subtitle;
  final String price;
  final String details;
  final int paletteIndex;
  final String? imageUrl;
  final String? restaurantId;
  final String? menuItemId;
}
