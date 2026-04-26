import 'dart:ui';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_ble_peripheral/flutter_ble_peripheral.dart';
import 'package:omniguard_shared/omniguard_shared.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const OmniGuardStaffApp());
}

class OmniGuardStaffApp extends StatelessWidget {
  const OmniGuardStaffApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OmniGuard Staff Hub',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF00C853), // Safety Green
        scaffoldBackgroundColor: const Color(0xFF121212),
        fontFamily: 'Inter',
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return const StaffDashboard();
        }
        return const LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login failed: \$e')));
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staff Login')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email (test@omniguard.com)')),
            const SizedBox(height: 16),
            TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
            const SizedBox(height: 24),
            _isLoading 
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _login, child: const Text('Secure Login')),
          ],
        ),
      ),
    );
  }
}

class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  final FlutterBlePeripheral blePeripheral = FlutterBlePeripheral();
  bool _isBleActive = false;

  @override
  void initState() {
    super.initState();
    _initBleMesh();
  }

  Future<void> _initBleMesh() async {
    try {
      // Setup BLE peripheral advertising
      final AdvertiseData advertiseData = AdvertiseData(
        serviceUuid: 'bf27730d-860a-4e09-889c-2d8b6a9e0fe7',
        manufacturerId: 1234,
        manufacturerData: Uint8List.fromList([1, 2, 3]),
      );
      
      final AdvertiseSettings advertiseSettings = AdvertiseSettings(
        advertiseMode: AdvertiseMode.advertiseModeBalanced,
        txPowerLevel: AdvertiseTxPower.advertiseTxPowerMedium,
        connectable: true,
      );
      
      await blePeripheral.start(advertiseData: advertiseData, advertiseSettings: advertiseSettings);
      
      // Start scanning for other nodes
      await FlutterBluePlus.startScan(
        withServices: [Guid('bf27730d-860a-4e09-889c-2d8b6a9e0fe7')],
        timeout: const Duration(seconds: 15),
      );

      setState(() {
        _isBleActive = true;
      });
    } catch (e) {
      print("BLE Error: \$e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Command Center', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isBleActive ? Icons.bluetooth_connected : Icons.bluetooth_disabled, 
              color: _isBleActive ? Colors.blueAccent : Colors.grey),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          )
        ],
      ),
      body: Row(
        children: [
          // Left Panel: Real-time Heatmap
          Expanded(
            flex: 2,
            child: _buildHeatmapSection(),
          ),
          
          // Right Panel: Active Incidents List
          Expanded(
            flex: 1,
            child: _buildTasksSection(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Live Incident Heatmap", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('incidents').orderBy('timestamp', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text("All Clear", style: TextStyle(color: Colors.green, fontSize: 24)));
                }
                
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final analysis = data['ai_analysis'] as Map<String, dynamic>?;
                    final unsafeNodes = List<String>.from(analysis?['unsafe_nodes'] ?? []);
                    
                    return ListTile(
                      leading: const Icon(Icons.local_fire_department, color: Colors.red),
                      title: Text("Incident at \${data['location_node'] ?? 'Unknown'}"),
                      subtitle: Text("Unsafe Zones: \${unsafeNodes.join(', ')}"),
                      trailing: Text("Severity: \${analysis?['severity'] ?? 'N/A'}", style: const TextStyle(color: Colors.orange)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksSection() {
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 16, right: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Active Tasks", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildTaskCard("Evacuate Hall 1", "High Priority", Colors.redAccent),
                _buildTaskCard("Check Exit Main", "Medium Priority", Colors.orangeAccent),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(String title, String priority, Color color) {
    return Card(
      color: Colors.black26,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color, radius: 8),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: Text(priority, style: TextStyle(color: Colors.white54, fontSize: 12)),
        trailing: const Icon(Icons.check_circle_outline, color: Colors.white38),
      ),
    );
  }
}
