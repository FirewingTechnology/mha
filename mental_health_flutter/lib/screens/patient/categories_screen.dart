import 'package:flutter/material.dart';
import 'package:mental_health_flutter/models/models.dart';
import 'package:mental_health_flutter/services/department_service.dart';
import 'package:mental_health_flutter/screens/patient/doctor_search_screen.dart';
import 'package:logger/logger.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final DepartmentService _departmentService = DepartmentService();
  final Logger _logger = Logger();

  List<Department> departments = [];
  List<Department> filteredDepartments = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    try {
      setState(() => isLoading = true);
      final depts = await _departmentService.getDepartments();
      setState(() {
        departments = depts;
        filteredDepartments = depts;
        isLoading = false;
      });
    } catch (e) {
      _logger.e('Error loading departments: $e');
      setState(() {
        errorMessage = 'Failed to load categories: $e';
        isLoading = false;
      });
    }
  }

  void _filterDepartments(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredDepartments = departments;
      } else {
        filteredDepartments = departments
            .where((d) =>
                d.name.toLowerCase().contains(query.toLowerCase()) ||
                (d.description?.toLowerCase().contains(query.toLowerCase()) ??
                    false))
            .toList();
      }
    });
  }

  Future<void> _selectCategory(Department department) async {
    try {
      // Navigate to doctor search with department filter
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DoctorSearchScreen(
            department: department,
          ),
        ),
      );
    } catch (e) {
      _logger.e('Error navigating: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Categories',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              onChanged: _filterDepartments,
              decoration: InputDecoration(
                hintText: 'Search categories...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // Content
          Expanded(
            child: isLoading
                ? Center(
                    child: CircularProgressIndicator(),
                  )
                : errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.red,
                            ),
                            SizedBox(height: 16),
                            Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.red),
                            ),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadDepartments,
                              child: Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : filteredDepartments.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.category_outlined,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No categories found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : GridView.builder(
                            padding: EdgeInsets.all(12),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 1.1,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: filteredDepartments.length,
                            itemBuilder: (_, index) => _buildCategoryCard(
                              filteredDepartments[index],
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(Department department) {
    return GestureDetector(
      onTap: () => _selectCategory(department),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.withOpacity(0.8),
              Colors.blue[600]!,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon/Avatar
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  _getCategoryIcon(department.name),
                  size: 32,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 12),
            // Category Name
            Text(
              department.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            // Doctor Count
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${department.doctorCount ?? 0} Doctors',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();
    if (name.contains('anxiety')) return Icons.psychology;
    if (name.contains('depression')) return Icons.sentiment_dissatisfied;
    if (name.contains('stress')) return Icons.self_improvement;
    if (name.contains('sleep')) return Icons.bedtime;
    if (name.contains('trauma')) return Icons.warning;
    if (name.contains('adhd')) return Icons.lightbulb;
    if (name.contains('ocd')) return Icons.check_circle;
    if (name.contains('bipolar')) return Icons.trending_up;
    if (name.contains('counseling')) return Icons.group;
    if (name.contains('therapy')) return Icons.healing;
    return Icons.local_hospital;
  }
}
