import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/communication/spoken_phrases.dart';

// The recording page (tool/voice_recorder) shows the sentences listed in
// phrases.json, and assets/audio/speech/manifest.json holds the ones already
// recorded. These tests keep both in step with what the app really says.
void main() {
  const clipFolder = 'assets/audio/speech';
  const phrasesPath = 'tool/voice_recorder/phrases.json';

  Map<String, String> readManifest() {
    final file = File('$clipFolder/manifest.json');
    if (!file.existsSync()) return {};
    return Map<String, String>.from(jsonDecode(file.readAsStringSync()) as Map);
  }

  test('the recording page lists every sentence the app says', () {
    final listed = List<String>.from(
      jsonDecode(File(phrasesPath).readAsStringSync()) as List,
    );
    final spoken = spokenPhrases();

    expect(
      spoken.where((phrase) => !listed.contains(phrase)),
      isEmpty,
      reason: 'Add these sentences to $phrasesPath',
    );
    expect(
      listed.where((phrase) => !spoken.contains(phrase)),
      isEmpty,
      reason: 'The app no longer says these; remove them from $phrasesPath',
    );
  });

  test('every recording belongs to a sentence the app says', () {
    final spoken = spokenPhrases();
    expect(
      readManifest().keys.where((phrase) => !spoken.contains(phrase)),
      isEmpty,
    );
  });

  test('every recording in the manifest exists', () {
    final missingFiles = readManifest().values
        .where((clip) => !File('$clipFolder/$clip').existsSync())
        .toList();

    expect(missingFiles, isEmpty);
  });
}
