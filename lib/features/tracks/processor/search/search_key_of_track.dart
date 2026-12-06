import 'package:linglun/core/processor/search/build_search_variants.dart';

String searchKeyOfTrack({
  required String titleText,
  required String titleSort,
  required List<String> artistTexts,
  required List<String> artistSorts,
  required String? albumText,
  required String? albumSort,
}) {
  final title = buildSearchVariants(titleText, titleSort);
  final artists = buildListSearchVariants(artistTexts, artistSorts);
  final album = (albumText == null || albumSort == null)
      ? ''
      : buildSearchVariants(albumText, albumSort);

  return '$title$artists$album';
}
