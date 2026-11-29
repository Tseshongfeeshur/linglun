import 'package:material_ui/material_ui.dart';

class CheckButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      // TODO: 多选模式尚未实现（待办）。
      onPressed: () {},
      icon: const Icon(Icons.check_box_outlined),
    );
  }
}
