import 'package:linglun/features/tracks/processor/group/group_tracks.dart';
import 'package:material_ui/material_ui.dart';

/// 弹出分组选择框（字母/假名/#……），返回所选分组键，取消返回 null。
Future<TrackListGroupHead?> showLetterSelectingDialog(
  BuildContext context,
  List<TrackListItemType> processedTracks,
  String currentLetter,
) {
  return showDialog<TrackListGroupHead>(
    context: context,
    useRootNavigator: true,
    builder: (context) {
      final heads = processedTracks.whereType<TrackListGroupHead>().toList();
      return AlertDialog(
        title: const Text('选择分组'),
        content: SizedBox(
          width: 300,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 48,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
              childAspectRatio: 1,
            ),
            itemCount: heads.length,
            itemBuilder: (context, index) => _LetterCell(
              letter: heads[index].group,
              isCurrent: heads[index].group == currentLetter,
              onTap: heads[index].group == currentLetter
                  ? null
                  : () => Navigator.pop(context, heads[index]),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
        ],
      );
    },
  );
}

class _LetterCell extends StatelessWidget {
  final String letter;
  final bool isCurrent;
  final void Function()? onTap;

  const new({required this.letter, required this.isCurrent, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: isCurrent ? scheme.primary : null,
        shape: BoxShape.circle,
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Center(
          child: Text(
            letter,
            style: TextStyle(
              color: isCurrent ? scheme.onPrimary : null,
              fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
