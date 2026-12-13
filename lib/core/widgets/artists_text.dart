import 'package:material_ui/material_ui.dart';

class ArtistsText extends StatelessWidget {
  final List<String> artists;
  final bool removed;
  const new({super.key, required this.artists, required this.removed});

  @override
  Widget build(BuildContext context) {
    final artistsStyle = TextStyle(
      fontSize: 13,
      color: Theme.of(context).colorScheme.onSecondaryContainer
          .withAlpha(removed ? 120 : 255),
      decoration: removed ? TextDecoration.lineThrough : null,
      decorationColor: Theme.of(context).colorScheme.onSecondaryContainer
          .withAlpha(160),
      overflow: TextOverflow.ellipsis,
    );
    return artists.isEmpty
        ? RichText(
            text: TextSpan(style: artistsStyle, text: '未知艺术家'),
          )
        : RichText(
            text: TextSpan(
              style: artistsStyle,
              children: [
                for (var i = 0; i < artists.length; i++)
                  TextSpan(
                    children: [
                      if (i != 0)
                        TextSpan(
                          text: ' / ',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface
                                .withAlpha(removed ? 60 : 120),
                          ),
                        ),
                      TextSpan(text: artists[i]),
                    ],
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
  }
}
