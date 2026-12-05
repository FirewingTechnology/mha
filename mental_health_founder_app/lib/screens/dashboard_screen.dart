import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/auth_service.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? aiData;
  Map<String, dynamic>? founderMetrics;
  bool isLoading = true;
  String? errorMessage;

  final AuthService _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoad();
  }

  void _checkAuthAndLoad() {
    if (!_auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _redirectToLogin('Please log in to access executive metrics.');
      });
      return;
    }
    fetchAiInsights();
  }

  void _redirectToLogin(String message) async {
    await _auth.clearSession();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen(initialMessage: message)),
      (route) => false,
    );
  }

  Future<void> fetchAiInsights() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _auth.authenticatedGet('/api/admin/ai/business-health'),
        _auth.authenticatedGet('/api/founder-os/metrics'),
      ]);
      final http.Response response = results[0];
      final http.Response metricsResp = results[1];

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        Map<String, dynamic>? parsedMetrics;
        if (metricsResp.statusCode == 200) {
          final metricsJson = jsonDecode(metricsResp.body);
          parsedMetrics = metricsJson['metrics'] as Map<String, dynamic>?;
        }
        setState(() {
          aiData = json['data'];
          founderMetrics = parsedMetrics;
          isLoading = false;
        });
      } else if (response.statusCode == 401 || response.statusCode == 403 || metricsResp.statusCode == 401 || metricsResp.statusCode == 403) {
        _redirectToLogin('Session expired or unauthorized. Please re-authenticate.');
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'Server returned HTTP ${response.statusCode}: ${response.reasonPhrase}';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Network connection error: $e';
      });
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to end your executive session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _auth.logout();
              _redirectToLogin('You have been logged out.');
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Founder Command Center'),
          backgroundColor: Colors.indigo,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null || aiData == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Founder Command Center'),
          backgroundColor: Colors.indigo,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: fetchAiInsights,
              tooltip: 'Retry',
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _confirmLogout,
              tooltip: 'Logout',
            ),
          ],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  errorMessage ?? 'Failed to load insights. Check backend connection.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: fetchAiInsights,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry Connection'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final int healthScore = aiData!['healthScore'] ?? 0;
    final int revForecast = aiData!['revenueForecast30Days']?.toInt() ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Founder Command Center', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchAiInsights,
            tooltip: 'Refresh Metrics',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Health Score Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Colors.indigo, Colors.blueAccent]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AI Health Score', style: TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text('$healthScore/100', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Icon(Icons.health_and_safety, color: Colors.white, size: 64),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Forecast
            Row(
              children: [
                Expanded(
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.trending_up, color: Colors.green),
                          const SizedBox(height: 8),
                          const Text('30-Day Forecast', style: TextStyle(color: Colors.grey)),
                          Text('₹$revForecast', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.apartment, color: Colors.indigo),
                          const SizedBox(height: 8),
                          const Text('Active Tenants', style: TextStyle(color: Colors.grey)),
                          Text(
                            founderMetrics != null
                                ? '${founderMetrics!['totalActiveTenants'] ?? 0}'
                                : 'N/A',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const Text('Strategic Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  aiData!['summary'] ?? 'No summary available.',
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            ),

            const SizedBox(height: 24),
            const Text('Key Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...List<Widget>.generate((aiData!['insights'] as List? ?? []).length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.circle, size: 10, color: Colors.indigo),
                    const SizedBox(width: 8),
                    Expanded(child: Text(aiData!['insights'][index], style: const TextStyle(fontSize: 15))),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
