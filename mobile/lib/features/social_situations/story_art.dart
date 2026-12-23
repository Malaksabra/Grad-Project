import '../../shared/widgets/section_art.dart';

/// The drawing on the card of each situation, by the id of its story. A new
/// story without a drawing here shows the picture from the stories file.
const Map<String, SectionArtKind> storyArt = {
  'play_with_friend': SectionArtKind.playTogether,
  'creative_turns': SectionArtKind.takingTurns,
  'sharing': SectionArtKind.sharing,
  'feelings': SectionArtKind.feelings,
};
