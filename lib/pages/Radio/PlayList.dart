import 'package:audio_service/audio_service.dart';

import '../../services/RadioService.dart';

Future<List<MediaItem>> buildPlaylistFromSeason(
  int seasonId,
  RadioService radioService,
) async {
  final episodes = await radioService.getEpisodeList(seasonId: seasonId);

  return episodes.map((episode) {
    return MediaItem(
      id: episode.id.toString(),
      title: episode.name,
      artist: episode.languageName,
      album: episode.seasonName,
      extras: {'url': episode.audioUrl},
    );
  }).toList();
}
