import 'package:flutter/material.dart';
import 'package:omniguard_shared/models.dart';

class IndoorMapWidget extends StatelessWidget {
  final Map<String, OmniNode> nodes;
  final List<OmniEdge> edges;
  final List<OmniNode>? safePath;
  final List<String> unsafeNodeIds;

  const IndoorMapWidget({
    super.key,
    required this.nodes,
    required this.edges,
    this.safePath,
    this.unsafeNodeIds = const [],
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, double.infinity),
      painter: _IndoorMapPainter(
        nodes: nodes,
        edges: edges,
        safePath: safePath,
        unsafeNodeIds: unsafeNodeIds,
      ),
    );
  }
}

class _IndoorMapPainter extends CustomPainter {
  final Map<String, OmniNode> nodes;
  final List<OmniEdge> edges;
  final List<OmniNode>? safePath;
  final List<String> unsafeNodeIds;

  _IndoorMapPainter({
    required this.nodes,
    required this.edges,
    this.safePath,
    this.unsafeNodeIds = const [],
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Determine bounds to scale properly
    double minX = double.infinity, minY = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity;

    for (var node in nodes.values) {
      if (node.x < minX) minX = node.x;
      if (node.x > maxX) maxX = node.x;
      if (node.y < minY) minY = node.y;
      if (node.y > maxY) maxY = node.y;
    }

    // Add padding
    minX -= 50; minY -= 50;
    maxX += 50; maxY += 50;

    double scaleX = size.width / (maxX - minX);
    double scaleY = size.height / (maxY - minY);
    double scale = scaleX < scaleY ? scaleX : scaleY;

    Offset _scalePoint(double x, double y) {
      return Offset(
        (x - minX) * scale + (size.width - (maxX - minX) * scale) / 2,
        (y - minY) * scale + (size.height - (maxY - minY) * scale) / 2,
      );
    }

    final edgePaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final safeEdgePaint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    // Draw all edges
    for (var edge in edges) {
      final n1 = nodes[edge.from];
      final n2 = nodes[edge.to];
      if (n1 != null && n2 != null) {
        canvas.drawLine(_scalePoint(n1.x, n1.y), _scalePoint(n2.x, n2.y), edgePaint);
      }
    }

    // Draw safe path edges
    if (safePath != null && safePath!.length > 1) {
      for (int i = 0; i < safePath!.length - 1; i++) {
        final n1 = safePath![i];
        final n2 = safePath![i + 1];
        canvas.drawLine(_scalePoint(n1.x, n1.y), _scalePoint(n2.x, n2.y), safeEdgePaint);
      }
    }

    // Draw nodes
    for (var node in nodes.values) {
      final isUnsafe = unsafeNodeIds.contains(node.id);
      final isSafePath = safePath?.any((n) => n.id == node.id) ?? false;
      final isExit = node.type == 'exit';

      Color nodeColor = Colors.grey;
      if (isUnsafe) {
        nodeColor = Colors.redAccent;
      } else if (isExit) {
        nodeColor = Colors.orangeAccent;
      } else if (isSafePath) {
        nodeColor = Colors.greenAccent;
      }

      final nodePaint = Paint()..color = nodeColor;
      canvas.drawCircle(_scalePoint(node.x, node.y), isExit ? 12 : 8, nodePaint);
      
      // Draw label
      final textSpan = TextSpan(
        text: node.type == 'exit' ? 'EXIT' : node.id.split('_').last,
        style: const TextStyle(color: Colors.white70, fontSize: 10),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      final offset = _scalePoint(node.x, node.y);
      textPainter.paint(canvas, Offset(offset.dx - textPainter.width / 2, offset.dy + 15));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
