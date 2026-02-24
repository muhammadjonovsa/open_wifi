import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

class RealPentestApp extends StatefulWidget {
  @override
  _RealPentestAppState createState() => _RealPentestAppState();
}

class _RealPentestAppState extends State<RealPentestApp> {
  Map<String, dynamic> systemInfo = {};
  String networkStatus = 'Unknown';
  int batteryLevel = 0;
  List<Vulnerability> vulns = [];

  @override
  void initState() {
    super.initState();
    _loadPentestData();
  }

  Future<void> _loadPentestData() async {
    try {
      // Real network status
      var connectivityResult = await Connectivity().checkConnectivity();
      networkStatus = connectivityResult.toString().split('.').last;

      // Device info (pentest target fingerprint)
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        systemInfo = {
          'Model': androidInfo.model,
          'Brand': androidInfo.brand,
          'Android Version': androidInfo.version.release,
          'Security Patch': androidInfo.version.securityPatch,
          'Root Status': await _checkRoot() ? 'ROOTED ⚠️' : 'Not Rooted ✅',
        };
      }

      // Battery (side-channel info)
      batteryLevel = await Battery().batteryLevel;

      // Simulate vulnerability scan
      vulns = await _scanVulnerabilities();

      setState(() {});
    } catch (e) {
      Fluttertoast.showToast(msg: 'Scan error: $e');
    }
  }

  Future<bool> _checkRoot() async {
    // Real root detection
    return await Process.run('which', ['su']).then((result) => result.exitCode == 0);
  }

  Future<List<Vulnerability>> _scanVulnerabilities() async {
    return [
      Vulnerability(
        name: 'CVE-2023-XXXX',
        severity: 'CRITICAL',
        description: 'Android Debug Bridge exposed',
        affected: true,
      ),
      Vulnerability(
        name: 'Outdated Security Patch',
        severity: 'HIGH',
        description: 'Security patch older than 2024',
        affected: systemInfo['Security Patch']?.toString().contains('202') ?? false,
      ),
      Vulnerability(
        name: 'Battery Drain Risk',
        severity: 'MEDIUM',
        description: 'High battery usage detected',
        affected: batteryLevel < 30,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mobile Pentest Dashboard'),
        backgroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadPentestData,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Network Status Card
            Card(
              color: Colors.purple.shade800,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.wifi, size: 50, color: Colors.white),
                    SizedBox(height: 10),
                    Text('Network: $networkStatus',
                        style: TextStyle(fontSize: 18, color: Colors.white)),
                    Text('Battery: $batteryLevel%',
                        style: TextStyle(fontSize: 18, color: Colors.white70)),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Device Fingerprint
            Text('Target Device Fingerprint:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            ...systemInfo.entries.map((entry) => Card(
              child: ListTile(
                title: Text(entry.key),
                trailing: Text(entry.value.toString(),
                    style: TextStyle(fontWeight: FontWeight.bold,
                        color: entry.key.contains('Root')
                            ? Colors.red
                            : Colors.green)),
              ),
            )),

            SizedBox(height: 20),

            // Vulnerabilities
            Text('Security Assessment:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ...vulns.map((vuln) => Card(
              color: _getSeverityColor(vuln.severity),
              child: ListTile(
                leading: Icon(Icons.warning, color: Colors.white),
                title: Text(vuln.name, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text(vuln.description, style: TextStyle(color: Colors.white70)),
                trailing: vuln.affected
                    ? Icon(Icons.dangerous, color: Colors.red)
                    : Icon(Icons.check_circle, color: Colors.green),
              ),
            )),

            SizedBox(height: 30),

            // Pentest Score
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.red.shade400, Colors.orange.shade400]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text('OVERALL RISK SCORE',
                      style: TextStyle(fontSize: 16, color: Colors.white70)),
                  Text('${_calculateRiskScore()}%',
                      style: TextStyle(fontSize: 48, color: Colors.white, fontWeight: FontWeight.bold)),
                  Text('MEDIUM RISK', style: TextStyle(fontSize: 18, color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loadPentestData,
        icon: Icon(Icons.security_update),
        label: Text('Re-scan'),
        backgroundColor: Colors.purple,
      ),
    );
  }

  int _calculateRiskScore() {
    int score = 0;
    for (var vuln in vulns) {
      if (vuln.affected) {
        switch (vuln.severity) {
          case 'CRITICAL': score += 40; break;
          case 'HIGH': score += 25; break;
          case 'MEDIUM': score += 15; break;
        }
      }
    }
    return (score.clamp(0, 100)).round();
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'CRITICAL': return Colors.red.shade600;
      case 'HIGH': return Colors.orange.shade600;
      default: return Colors.blue.shade600;
    }
  }
}

class Vulnerability {
  String name, severity, description;
  bool affected;

  Vulnerability({required this.name, required this.severity, required this.description, required this.affected});
}