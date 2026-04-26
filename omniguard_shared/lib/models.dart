class OmniNode {
  final String id;
  final double x;
  final double y;
  final int floor;
  final String type; // "room", "exit", "hallway"

  OmniNode({
    required this.id,
    required this.x,
    required this.y,
    required this.floor,
    required this.type,
  });

  factory OmniNode.fromJson(Map<String, dynamic> json) {
    return OmniNode(
      id: json['id'],
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      floor: json['floor'] as int,
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'x': x,
      'y': y,
      'floor': floor,
      'type': type,
    };
  }
}

class OmniEdge {
  final String from;
  final String to;
  final double distance;
  final double weight;

  OmniEdge({
    required this.from,
    required this.to,
    required this.distance,
    this.weight = 1.0,
  });

  factory OmniEdge.fromJson(Map<String, dynamic> json) {
    return OmniEdge(
      from: json['from'],
      to: json['to'],
      distance: (json['distance'] as num).toDouble(),
      weight: (json['weight'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'from': from,
      'to': to,
      'distance': distance,
      'weight': weight,
    };
  }
}
