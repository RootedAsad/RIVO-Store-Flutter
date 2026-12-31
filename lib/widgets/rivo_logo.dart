import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';

class RivoLogo extends StatelessWidget {
  const RivoLogo({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 34 : 42,
          height: compact ? 34 : 42,
          decoration: BoxDecoration(
            color: RivoTheme.navy,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.shopping_bag_outlined,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'RIVO',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 19 : 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  color: RivoTheme.navy,
                ),
              ),
              if (!compact)
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'DISCOVER · SHOP · ENJOY',
                    style: TextStyle(
                      fontSize: 7,
                      letterSpacing: 1.05,
                      color: RivoTheme.blue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
