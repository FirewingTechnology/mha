import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? aiData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAiInsights();
  }

  Future<void> fetchAiInsights() async {
    try {
      // Assuming device is running emulator or connecting to local network
      final response = await http.get(Uri.parse('http://10.0.2.2:8000/api/admin/ai/business-health'));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        setState(() {
          aiData = json['data'];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching AI insights: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Founder Command Center')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (aiData == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Founder Command Center')),
        body: Center(child: Text('Failed to load insights. Check backend connection.')),
      );
    }

    final int healthScore = aiData!['healthScore'] ?? 0;
    final int revForecast = aiData!['revenueForecast30Days']?.toInt() ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Founder Command Center', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Health Score Card
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.indigo, Colors.blueAccent]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AI Health Score', style: TextStyle(color: Colors.white70, fontSize: 16)),
                      SizedBox(height: 8),
                      Text('$healthScore/100', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Icon(Icons.health_and_safety, color: Colors.white, size: 64),
                ],
              ),
            ),
            
            SizedBox(height: 24),
            
            // Forecast
            Row(
              children: [
                Expanded(
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Icon(Icons.trending_up, color: Colors.green),
                          SizedBox(height: 8),
                          Text('30-Day Forecast', style: TextStyle(color: Colors.grey)),
                          Text('₹$revForecast', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange),
                          SizedBox(height: 8),
                          Text('System Alerts', style: TextStyle(color: Colors.grey)),
                          Text('0 Critical', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 24),
            Text('Strategic Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Card(
              elevation: 1,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  aiData!['summary'] ?? 'No summary available.',
                  style: TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
            ),

            SizedBox(height: 24),
            Text('Key Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            ...List<Widget>.generate((aiData!['insights'] as List? ?? []).length, (index) {
              return Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.circle, size: 10, color: Colors.indigo),
                    SizedBox(width: 8),
                    Expanded(child: Text(aiData!['insights'][index], style: TextStyle(fontSize: 15))),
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
