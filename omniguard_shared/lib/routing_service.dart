import 'dart:collection';
import 'package:omniguard_shared/models.dart';

class RoutingService {
  final Map<String, OmniNode> nodes;
  final List<OmniEdge> edges;
  
  // Adjacency list: node id -> list of edges starting from this node
  late Map<String, List<OmniEdge>> adjacencyList;

  RoutingService({required this.nodes, required this.edges}) {
    _buildGraph();
  }

  void _buildGraph() {
    adjacencyList = {};
    for (var nodeId in nodes.keys) {
      adjacencyList[nodeId] = [];
    }

    for (var edge in edges) {
      // Assuming undirected graph for indoor navigation, so add both directions
      adjacencyList[edge.from]?.add(edge);
      // Create a reverse edge for the undirected graph
      adjacencyList[edge.to]?.add(OmniEdge(
        from: edge.to,
        to: edge.from,
        distance: edge.distance,
        weight: edge.weight,
      ));
    }
  }

  /// Finds the shortest safe path from startNodeId to any node of type 'exit'
  /// Avoids nodes present in unsafeNodes list.
  List<OmniNode>? findShortestSafePathToExit(String startNodeId, List<String> unsafeNodes) {
    if (!nodes.containsKey(startNodeId)) return null;

    // Dijkstra's algorithm structures
    Map<String, double> distances = {};
    Map<String, String> previousNodes = {};
    Set<String> visited = {};
    
    // Priority queue (we'll just use a simple list sorted on insertion/extraction for small graphs)
    // A proper PriorityQueue should be used for large graphs
    List<String> unvisited = [];

    for (var nodeId in nodes.keys) {
      distances[nodeId] = double.infinity;
      if (!unsafeNodes.contains(nodeId)) {
        unvisited.add(nodeId);
      }
    }

    distances[startNodeId] = 0;

    while (unvisited.isNotEmpty) {
      // Find node with minimum distance
      unvisited.sort((a, b) => distances[a]!.compareTo(distances[b]!));
      String currentNodeId = unvisited.removeAt(0);

      // If shortest distance is infinity, the remaining nodes are unreachable
      if (distances[currentNodeId] == double.infinity) {
        break;
      }

      visited.add(currentNodeId);

      // Check if we reached an exit
      if (nodes[currentNodeId]?.type == 'exit') {
        return _buildPath(previousNodes, currentNodeId);
      }

      // Visit neighbors
      List<OmniEdge> neighbors = adjacencyList[currentNodeId] ?? [];
      for (var edge in neighbors) {
        String neighborId = edge.to;
        
        if (unsafeNodes.contains(neighborId) || visited.contains(neighborId)) {
          continue;
        }

        // Calculate alternative route distance
        double newDist = distances[currentNodeId]! + (edge.distance * edge.weight);

        if (newDist < distances[neighborId]!) {
          distances[neighborId] = newDist;
          previousNodes[neighborId] = currentNodeId;
        }
      }
    }

    // No path to exit found
    return null;
  }

  List<OmniNode> _buildPath(Map<String, String> previousNodes, String endNodeId) {
    List<OmniNode> path = [];
    String? currentId = endNodeId;

    while (currentId != null) {
      path.insert(0, nodes[currentId]!);
      currentId = previousNodes[currentId];
    }

    return path;
  }
}
