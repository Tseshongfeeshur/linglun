import 'package:linglun/core/processor/search/build_search_variants.dart';

String searchKeyOfAlbum({
  required String titleText,
  required String titleSort,
  required String artistTexts,
  required String artistSorts,
}) {
  final title = buildSearchVariants(titleText, titleSort);
  final artist = buildSearchVariants(artistTexts, artistSorts);

  return '$title$artist';
}
