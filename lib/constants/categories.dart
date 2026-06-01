class Category {
  final String id;
  final String label;
  final String image;
  final String? bgCategory;
  final List<int> jdbCategory;

  Category({
    required this.id,
    required this.label,
    required this.image,
    this.bgCategory,
    required this.jdbCategory,
  });
}

final List<Category> categories = [
  Category(
    id: 'slots',
    label: 'Slots',
    image: 'assets/images/slot.png',
    bgCategory: 'slots',
    jdbCategory: [0, 50, 57, 66, 140, 200],
  ),
  Category(
    id: 'fishing',
    label: 'Fishing',
    image: 'assets/images/favicon.png',
    bgCategory: 'fishing',
    jdbCategory: [7, 67],
  ),
  Category(
    id: 'arcade',
    label: 'Arcade',
    image: 'assets/images/arcade.png',
    bgCategory: 'arcade',
    jdbCategory: [9, 22, 56, 141, 201],
  ),
  Category(
    id: 'table-games',
    label: 'Table',
    image: 'assets/images/table.png',
    bgCategory: 'card',
    jdbCategory: [18, 142],
  ),
  Category(
    id: 'lottery',
    label: 'Lottery',
    image: 'assets/images/lotterry.png',
    bgCategory: 'lottery',
    jdbCategory: [12],
  ),
  Category(
    id: 'roulette',
    label: 'Roulette',
    image: 'assets/images/roulette.png',
    bgCategory: 'roulette',
    jdbCategory: [],
  ),
  Category(
    id: 'scratch',
    label: 'Scratch',
    image: 'assets/images/scratch.png',
    bgCategory: 'scratch',
    jdbCategory: [],
  ),
  Category(
    id: 'dice',
    label: 'Dice',
    image: 'assets/images/dice.png',
    bgCategory: 'dice',
    jdbCategory: [],
  ),
  Category(
    id: 'casual',
    label: 'Casual',
    image: 'assets/images/casual.png',
    bgCategory: 'casual',
    jdbCategory: [],
  ),
];
