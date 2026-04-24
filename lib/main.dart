import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const CyberShieldApp());
}

class CyberShieldApp extends StatelessWidget {
  const CyberShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.blueAccent,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String result = "System Ready to Scan";
  bool isLoading = false;
  Color statusColor = Colors.blueAccent;

  // ඔයාගේ Computer එකේ IP Address එක සහිත API URL එක
  final String apiUrl = "http://192.168.1.7:5000/predict";

  Future<void> scanNetwork() async {
    setState(() {
      isLoading = true;
      result = "Analyzing Network Logs...";
    });

    // Model එක පරීක්ෂා කිරීමට අවශ්‍ය Sample Data (Anomalous Row එකක්)
    Map<String, dynamic> sampleLog = {
      "duration": 0,
      "protocol_type": "tcp",
      "service": "http",
      "flag": "SF",       // සාර්ථක සම්බන්ධතාවයක්
      "src_bytes": 250,
      "dst_bytes": 5000,
      "land": 0,
      "wrong_fragment": 0,
      "urgent": 0,
      "hot": 0,
      "num_failed_logins": 0,
      "logged_in": 1,
      "num_compromised": 0,
      "root_shell": 0,
      "su_attempted": 0,
      "num_root": 0,
      "num_file_creations": 0,
      "num_shells": 0,
      "num_access_files": 0,
      "num_outbound_cmds": 0,
      "is_host_login": 0,
      "is_guest_login": 0,
      "count": 1,
      "srv_count": 1,
      "serror_rate": 0,
      "srv_serror_rate": 0,
      "rerror_rate": 0,   // වැරදි කිසිවක් නැත
      "srv_rerror_rate": 0,
      "same_srv_rate": 1,
      "diff_srv_rate": 0,
      "srv_diff_host_rate": 0,
      "dst_host_count": 255,
      "dst_host_srv_count": 255,
      "dst_host_same_srv_rate": 1,
      "dst_host_diff_srv_rate": 0,
      "dst_host_same_src_port_rate": 0.01,
      "dst_host_srv_diff_host_rate": 0,
      "dst_host_serror_rate": 0,
      "dst_host_srv_serror_rate": 0,
      "dst_host_rerror_rate": 0,
      "dst_host_srv_rerror_rate": 0
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(sampleLog),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          if (data['prediction'] == "Anomalous") {
            result = "🚨 THREAT DETECTED!";
            statusColor = Colors.red;
          } else {
            result = "✅ SYSTEM SECURE";
            statusColor = Colors.green;
          }
        });
      } else {
        setState(() {
          result = "Server Error: ${response.statusCode}";
          statusColor = Colors.orange;
        });
      }
    } catch (e) {
      setState(() {
        result = "Connection Failed!\nCheck if Server is running.";
        statusColor = Colors.orange;
      });
      print("Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🛡️ CYBER SENTINEL AI"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ලස්සන Result Display එකක්
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: statusColor, width: 3),
                  boxShadow: [
                    BoxShadow(color: statusColor.withOpacity(0.2), blurRadius: 20)
                  ]
              ),
              child: Column(
                children: [
                  Icon(
                    statusColor == Colors.red ? Icons.security_update_warning : Icons.shield_outlined,
                    size: 100,
                    color: statusColor,
                  ),
                  const SizedBox(height: 25),
                  Text(
                    result,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                        letterSpacing: 1.2
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),

            // Scan Button
            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton(
                onPressed: isLoading ? null : scanNetwork,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 10,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "START NETWORK ANALYSIS",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}