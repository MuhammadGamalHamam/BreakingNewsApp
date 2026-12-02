import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// App bar title: the tab name in Black Ops One, followed by
/// " News" in Monoton, in the theme's secondary (red) colour.
class AppBarTitle extends StatelessWidget {
  const AppBarTitle(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: Text(
            name,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.blackOpsOne(
              fontSize: 35,
              color:
                  Theme.of(context).textTheme.titleLarge?.color ?? Colors.black,
            ),
          ),
        ),
        Text(
          ' News',
          style: GoogleFonts.monoton(
            fontSize: 35,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ],
    );
  }
}
