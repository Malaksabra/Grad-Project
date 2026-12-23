// Image paths of the games section.
// The files live in assets/images/games/, which is registered in pubspec.yaml.
class GamesImages {
  const GamesImages._();

  static const String _folder = 'assets/images/games';

  // The picture of the memory game on the games list page.
  static const String memoryCards = '$_folder/Memory.jpeg';

  // The pictures of the other two games on the games list page.
  static const String puzzleCards = '$_folder/puzzle_cards.png';
  static const String oddOneOutCards = '$_folder/OddOneOut.jpeg';
  static const String circuitCards = '$_folder/Circuit.gif';
  static const String colorCodeCards = '$_folder/ColorCode.png';

  // Small pictures from Noto Emoji (Google), used instead of emoji characters.
  static const String controller = '$_folder/controller.png';
  static const String timer = '$_folder/timer.png';
  static const String question = '$_folder/question.png';
  static const String alarm = '$_folder/alarm.png';

  // The pictures on the memory cards. The biggest level uses all six.
  static const List<String> fruits = [
    '$_folder/apple.jpg',
    '$_folder/banana.jpg',
    '$_folder/mango.jpg',
    '$_folder/orange.jpg',
    '$_folder/strawberry.jpg',
    '$_folder/watermelon.jpg',
  ];

  // The vegetables of the "pick the different one" game. Each round shows
  // fruits with one vegetable, or vegetables with one fruit.
  static const List<String> vegetables = [
    '$_folder/carrot.jpeg',
    '$_folder/broccoli.jpeg',
    '$_folder/corn.jpeg',
    '$_folder/eggplant.jpeg',
    '$_folder/cucumber.jpeg',
  ];

  // The pictures of the puzzle, one list for each level. The easy ones are
  // one big thing whose parts all look different; the hard ones are full of
  // small details.
  static const List<List<String>> puzzles = [
    [
      '$_folder/puzzle_house.png',
      '$_folder/puzzle_cat.png',
      '$_folder/puzzle_car.png',
    ],
    [
      '$_folder/puzzle_plane.png',
      '$_folder/puzzle_boat.png',
      '$_folder/puzzle_rocket.png',
    ],
    [
      '$_folder/puzzle_train.png',
      '$_folder/puzzle_turtle.png',
      '$_folder/puzzle_bus.png',
    ],
  ];

  /// The picture the child tries on before the puzzle.
  static const String practicePuzzle = '$_folder/puzzle_house.png';

  /// Width by height of the puzzle pictures, so they are never cut.
  static const double puzzleRatio = 4 / 5;
}
