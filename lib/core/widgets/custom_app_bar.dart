import 'package:material_ui/material_ui.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String titulo;
  final String? subtitulo;
  final List<Widget>? acciones;

  const CustomAppBar({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.acciones,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(titulo),

          if (subtitulo != null)
            Text(subtitulo!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      actions: acciones,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
