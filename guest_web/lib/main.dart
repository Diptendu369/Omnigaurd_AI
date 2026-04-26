import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'package:omniguard_shared/omniguard_shared.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const OmniGuardGuestApp());
}

class OmniGuardGuestApp extends StatelessWidget {
  const OmniGuardGuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OmniGuard AI - SOS',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFE50914),
        scaffoldBackgroundColor: const Color(0xFF0F0F1A),
        fontFamily: 'Roboto',
      ),
      home: const SOSScreen(),
    );
  }
}

class SOSScreen extends StatefulWidget {
  const SOSScreen({super.key});

  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen> with SingleTickerProviderStateMixin {
  bool _isEmergencyActive = false;
  bool _isAnalyzing = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final _routingService = RoutingService(
    nodes: {
      'room_101': OmniNode(id: 'room_101', x: 50, y: 50, floor: 1, type: 'room'),
      'hall_1': OmniNode(id: 'hall_1', x: 150, y: 50, floor: 1, type: 'hallway'),
      'hall_2': OmniNode(id: 'hall_2', x: 150, y: 150, floor: 1, type: 'hallway'),
      'exit_main': OmniNode(id: 'exit_main', x: 250, y: 50, floor: 1, type: 'exit'),
      'exit_alt': OmniNode(id: 'exit_alt', x: 250, y: 150, floor: 1, type: 'exit'),
    },
    edges: [
      OmniEdge(from: 'room_101', to: 'hall_1', distance: 100),
      OmniEdge(from: 'room_101', to: 'hall_2', distance: 100),
      OmniEdge(from: 'hall_1', to: 'exit_main', distance: 100),
      OmniEdge(from: 'hall_2', to: 'exit_alt', distance: 100),
      OmniEdge(from: 'hall_1', to: 'hall_2', distance: 100),
    ],
  );

  final _aiService = AiService(apiKey: "AIzaSyAFSVGAcY7U08mUJPqie8CMw2Qg3goV1ug");

  List<OmniNode>? _safePath;
  List<String> _unsafeNodes = [];
  String _aiSummary = "Calculating safe route...";

  @override
  void initState() {
    super.initState();
    _signInAnonymously();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  Future<void> _signInAnonymously() async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } catch (e) {
      print("Auth error: \$e");
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _triggerSOS() async {
    setState(() {
      _isEmergencyActive = true;
      _isAnalyzing = true;
    });

    final analysis = await _aiService.analyzeIncident(
      incidentType: "Fire in Hall 1",
      locationNode: "hall_1",
      venueNodes: _routingService.nodes,
    );

    if (analysis != null) {
      setState(() {
        _aiSummary = "AI Alert (Severity \${analysis['severity']}): \${analysis['summary']}";
        _unsafeNodes = List<String>.from(analysis['unsafe_nodes'] ?? []);
      });
    }

    setState(() {
      _isAnalyzing = false;
      _safePath = _routingService.findShortestSafePathToExit('room_101', _unsafeNodes);
    });

    // Write to Firestore for real-time sync with Staff App
    try {
      await FirebaseFirestore.instance.collection('incidents').add({
        'type': 'fire',
        'status': 'active',
        'location_node': 'room_101',
        'timestamp': FieldValue.serverTimestamp(),
        'ai_analysis': analysis,
        'guest_uid': FirebaseAuth.instance.currentUser?.uid,
      });
    } catch (e) {
      print("Firestore write error: \$e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E1E32), Color(0xFF0F0F1A)],
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text(
                    "OmniGuard AI",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: _isEmergencyActive ? _buildMapOverlay() : _buildSOSButton(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSOSButton() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: GestureDetector(
                onTap: _triggerSOS,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.redAccent.withOpacity(0.8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.redAccent.withOpacity(0.5),
                        blurRadius: 30 * _pulseAnimation.value,
                        spreadRadius: 10 * _pulseAnimation.value,
                      )
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      "SOS",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 40),
        const Text(
          "Tap to request immediate assistance",
          style: TextStyle(color: Colors.white70, fontSize: 16),
        )
      ],
    );
  }

  Widget _buildMapOverlay() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 32),
                    SizedBox(width: 12),
                    Text(
                      "Evacuation Initiated",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  _aiSummary,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 32),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.greenAccent.withOpacity(0.5)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: _isAnalyzing
                          ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent))
                          : IndoorMapWidget(
                              nodes: _routingService.nodes,
                              edges: _routingService.edges,
                              safePath: _safePath,
                              unsafeNodeIds: _unsafeNodes,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
