import 'package:material_ui/material_ui.dart';

/// Isolate the vessel from the approved 852 x 1846 master for foreground
/// motion. The final frame and reduced-motion mode use the untouched image.
class VesselClip extends CustomClipper<Path> {
  const VesselClip();

  @override
  Path getClip(Size size) {
    final x = size.width / 852;
    final y = size.height / 1846;
    return Path()..addPolygon([
      for (final point in const [
        (108, 1370), (116, 1350), (116, 1308), (130, 1305),
        (130, 1278), (180, 1263), (207, 1250), (232, 1246),
        (232, 1211), (216, 1206), (216, 1192), (270, 1192),
        (272, 1159), (278, 1159), (284, 1146), (289, 1154),
        (292, 1140), (298, 1142), (303, 1155), (310, 1155),
        (312, 1181), (358, 1181), (358, 1192), (387, 1192),
        (388, 1209), (402, 1203), (460, 1204), (465, 1197),
        (501, 1197), (501, 1206), (524, 1207), (528, 1246),
        (503, 1322), (476, 1350), (381, 1430), (344, 1447),
        (287, 1458), (157, 1449), (122, 1436), (109, 1410),
      ])
        Offset(x * point.$1, y * point.$2),
    ], true);
  }

  @override
  bool shouldReclip(VesselClip oldClipper) => false;
}
