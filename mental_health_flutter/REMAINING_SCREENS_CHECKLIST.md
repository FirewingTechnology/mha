# Remaining Screens - Implementation Checklist

## Quick Start for Implementing New Screens

Each new screen should follow this pattern:

```dart
// 1. State variables for data, loading, filters
// 2. initState() to load initial data
// 3. Service method calls
// 4. Widget tree with proper states (loading, empty, data)
// 5. Filter/search functionality
// 6. Pagination if needed
```

## High Priority Screens to Implement

### 1. Dashboard Screen Enhancement (CRITICAL)
**File:** `lib/screens/patient/dashboard_screen.dart` (new file)

**Web App Reference:** mental_health_frontend/src/pages/user/Dashboard.jsx

**Features to Show:**
```
┌─────────────────────────────────┐
│  Patient Profile Card           │
│  Name, Gender, Age, Concern     │
│  Counselor, Last/Next Visit     │
└─────────────────────────────────┘

┌─────────────────────────────────┐
│  Session Summary                │
│  Depression: Mild               │
│  Anxiety: Moderate              │
│  Stress: Mild                   │
└─────────────────────────────────┘

┌─────────────────────────────────┐
│  Recommended Activities         │
│  ✓ Daily Meditation (10 mins)   │
│  ✓ Journaling (3x/week)         │
│  ✓ Therapy Sessions (weekly)    │
└─────────────────────────────────┘

┌─────────────────────────────────┐
│  Current Medications            │
│  Sertraline 50mg - Morning      │
│  Melatonin 3mg - Night          │
└─────────────────────────────────┘

┌─────────────────────────────────┐
│  Explore Today Items            │
│  🧘 Meditation  🏃 Yoga  etc    │
└─────────────────────────────────┘

┌─────────────────────────────────┐
│  Today's Tasks                  │
│  ☐ Task 1                       │
│  ☐ Task 2                       │
└─────────────────────────────────┘

┌─────────────────────────────────┐
│  Doctor Visits History          │
│  [Table with date, doctor, etc] │
└─────────────────────────────────┘
```

**Data Endpoints Needed:**
- `GET /api/patients/{id}` - Current user profile
- `GET /api/assessments` - Depression, Anxiety, Stress scores
- `GET /api/medicines` - Current medications
- `GET /api/appointments` - Recent appointments
- `GET /api/activities` - Recommended activities
- `GET /api/explore-items` - Today's exploration items

**Implementation Steps:**
1. Create new file with proper imports
2. Define state variables for each data type
3. Create load methods for each API endpoint
4. Display data in proper cards/widgets
5. Format dates and currency properly
6. Add loading and error states

---

### 2. Appointments Screen Enhancement (HIGH PRIORITY)
**File:** `lib/screens/patient/appointments_screen.dart` (new file)

**Current Location:** Tab within patient_dashboard.dart - Tab 2

**Features to Show:**
```
Search: ___________
Filter: [Status ▼]

┌─────────────────────────────────┐
│ Dr. John Doe                    │
│ Cardiologist                    │
│ 2024-01-15 at 2:00 PM          │
│ Status: Scheduled              │
│ [Reschedule] [Cancel]          │
└─────────────────────────────────┘

[Pagination]
```

**Data Structure:**
```dart
List<Appointment> appointments = [
  {
    id, doctor, scheduledAt, status, fee, reason, notes, etc
  }
]
```

**Filter Options:**
- All / Scheduled / Completed / Cancelled

**Implementation Steps:**
1. Extract from _buildAppointmentsTab()
2. Add search functionality
3. Add status filter
4. Implement reschedule dialog
5. Implement cancel confirmation
6. Show appointment details
7. Format dates properly

---

### 3. Medicines Screen (HIGH PRIORITY)
**File:** `lib/screens/patient/medicines_screen.dart` (new file)

**Features to Show:**
```
Search: _________ [Filter ▼]

┌──────────────────────────────────┐
│ Sertraline                       │
│ SSRI Antidepressant             │
│ 50mg - Tablet                    │
│ Morning - Take with food         │
│ In Stock (30 remaining)          │
│ [Refill Request]                │
└──────────────────────────────────┘
```

**Filter Options:**
- All / Active / Inactive / Completed

**Data Endpoints Needed:**
- `GET /api/medicines?query=X&category=Y&page=Z`

**Implementation Steps:**
1. Create medicines screen file
2. Fetch medicines with pagination
3. Implement search by name
4. Add category filter
5. Show dosage, frequency, notes
6. Add refill request button
7. Show stock status

---

### 4. Prescriptions Screen (HIGH PRIORITY)
**File:** `lib/screens/patient/prescriptions_screen.dart` (new file)

**Features to Show:**
```
Filter: [Doctor ▼] [Date ▼]

┌──────────────────────────────────┐
│ Dr. Sarah Smith                  │
│ Psychiatrist                     │
│ Prescribed: 2024-01-10          │
│                                  │
│ Medicines:                       │
│ • Sertraline 50mg - Morning      │
│ • Melatonin 3mg - Night          │
│                                  │
│ Duration: 3 months               │
│ [View PDF] [Download]            │
└──────────────────────────────────┘
```

**Data Endpoints Needed:**
- `GET /api/prescriptions?page=X`

**Implementation Steps:**
1. Create prescriptions screen
2. Fetch prescriptions with pagination
3. Show doctor/counselor details
4. List medicines with dosages
5. Show dates and duration
6. Add download functionality
7. Show prescription PDF if available

---

### 5. Self Healing Screens
**Files:**
- `lib/screens/patient/self_healing/meditate_screen.dart`
- `lib/screens/patient/self_healing/motion_screen.dart`
- `lib/screens/patient/self_healing/self_talk_screen.dart`
- `lib/screens/patient/self_healing/mood_tracker_screen.dart`

#### 5a. Meditate Screen
**Features:**
```
┌──────────────────────────────────┐
│  Featured Meditation             │
│                                  │
│  🎧 10-minute calm meditation   │
│                                  │
│  [▶ Play] [⏱ 10 min]            │
│                                  │
│  Helps: Anxiety, Stress          │
│  Category: Sleep                 │
└──────────────────────────────────┘

Recent Meditations
- Morning Calm (5 min) - 2024-01-15
- Evening Peace (10 min) - 2024-01-14
```

**Implementation:**
- Audio player UI
- Timer functionality
- Session history
- Favorites/bookmarks

#### 5b. Feel the Motion Screen
**Features:**
```
Exercises by Category: [All ▼]

┌──────────────────────────────────┐
│  Yoga Sun Salutation             │
│  ☀️  [Watch Video]               │
│  Duration: 15 min                │
│  Difficulty: Beginner            │
│  Benefits: Flexibility, Energy    │
└──────────────────────────────────┘
```

**Implementation:**
- Video player
- Exercise instructions
- Duration & difficulty
- Category filtering

#### 5c. Gentle Self Talk Screen
**Features:**
```
Today's Prompt:
"What are you grateful for today?"

[Write Journal Entry...]

[Save Entry] [Save as Private]

Recent Entries:
- 2024-01-15: "Grateful for health..."
- 2024-01-14: "Grateful for family..."
```

**Implementation:**
- Daily prompts
- Journal CRUD
- Privacy settings
- Entry history with dates

#### 5d. Mood Tracker Screen
**Features:**
```
How are you feeling?
[😊] [😐] [😕] [😢] [😤]

Notes: ___________

[Save Mood] [View History]

┌──────────────────────────────────┐
│  Mood History (Last 7 Days)      │
│                                  │
│  Graph showing mood over time    │
│                                  │
│  Happy: 3 days                   │
│  Neutral: 2 days                 │
│  Sad: 2 days                     │
└──────────────────────────────────┘
```

**Implementation:**
- Mood emoji selector
- Optional notes
- Storage and history
- Chart visualization
- Daily trend analysis

---

### 6. Games Screen
**File:** `lib/screens/patient/games_screen.dart`

**Features:**
```
Relaxing Games Collection

┌──────────────────────────────┐
│  Brain Puzzle               │
│  🧩                         │
│  [▶ Play]                   │
│  Helps: Focus, Concentration│
└──────────────────────────────┘

┌──────────────────────────────┐
│  Meditation Match           │
│  🎴                         │
│  [▶ Play]                   │
│  Helps: Mindfulness         │
└──────────────────────────────┘
```

**Implementation:**
- Game cards grid
- External game links/webview
- Play tracking
- Achievements

---

### 7. Call History Screen
**File:** `lib/screens/patient/call_history_screen.dart`

**Features:**
```
Filter: [All ▼] [Doctors ▼]

Date        | Person          | Duration | Status
2024-01-15  | Dr. John Doe    | 25 min   | Completed
2024-01-14  | Sarah Counselor | 30 min   | Completed
2024-01-13  | Dr. Jane Smith  | 15 min   | Missed
```

**Data Endpoints Needed:**
- `GET /api/calls/history?page=X&filter=Y`

**Implementation:**
- Call list table/cards
- Duration formatting
- Status colors (completed/missed)
- Person details
- Pagination
- Filter by type

---

### 8. Wallet Screen
**File:** `lib/screens/patient/wallet_screen.dart`

**Features:**
```
┌────────────────────────────────┐
│  Wallet Balance                │
│  ₹ 5,000.00                    │
│  [Add Money] [Withdraw]        │
└────────────────────────────────┘

Transaction History

2024-01-15  | Doctor Appointment  | -₹500   | Completed
2024-01-14  | Add Money (Razorpay)| +₹1000  | Completed
2024-01-13  | Prescription Refill | -₹300   | Completed

[Pagination]
```

**Data Endpoints Needed:**
- `GET /api/payments/wallet` - Balance
- `GET /api/payments/transactions?page=X` - History
- `POST /api/payments/add-money` - Add funds
- `POST /api/payments/withdraw` - Withdraw

**Implementation:**
- Wallet balance display
- Transaction list with pagination
- Add money flow
- Withdraw flow
- Filter by type
- Date formatting

---

### 9. Enhanced Chat Screen
**Current Location:** Tab 3 in patient_dashboard.dart

**Features:**
```
Active Chats

┌──────────────────────────────┐
│ Dr. John Doe                 │
│ "Hi, how are you feeling?"   │
│ 2:30 PM • 🔵 Online          │
│ [Open Chat]                  │
└──────────────────────────────┘
```

**Implementation:**
- List of chat rooms
- Last message preview
- Unread count badge
- Online status indicator
- Typing indicator
- Real-time updates

---

## Implementation Priority & Timeline

### Phase 1 (Critical - Do First)
- [ ] Dashboard Screen Enhancement
- [ ] Appointments Screen
- [ ] Doctors Screen (Already Done ✅)
- [ ] Counselors Screen (Already Done ✅)

### Phase 2 (High - Do Second)
- [ ] Medicines Screen
- [ ] Prescriptions Screen
- [ ] Wallet Screen

### Phase 3 (Medium - Do Third)
- [ ] Self Healing Screens (4 screens)
- [ ] Call History Screen
- [ ] Games Screen

### Phase 4 (Enhancement)
- [ ] Enhanced Chat Screen
- [ ] Enhanced Profile Screen
- [ ] Real-time updates

## Code Template for New Screens

```dart
import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../services/appointment_service.dart'; // or other service
import '../../models/user_model.dart'; // or other model

class ScreenNameScreen extends StatefulWidget {
  const ScreenNameScreen({super.key});

  @override
  State<ScreenNameScreen> createState() => _ScreenNameScreenState();
}

class _ScreenNameScreenState extends State<ScreenNameScreen> {
  // Services
  late ServiceName _service;
  
  // Data
  List<ModelName> _items = [];
  bool _isLoading = false;
  
  // Filters (if needed)
  TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  
  // Pagination (if needed)
  int _currentPage = 1;
  int _totalPages = 1;
  final int _itemsPerPage = 10;

  @override
  void initState() {
    super.initState();
    _service = ServiceName();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // API call with filters
      final items = await _service.getItems(
        page: _currentPage,
        limit: _itemsPerPage,
      );
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen Title'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: ThemeConfig.textPrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 64, color: ThemeConfig.textSecondary),
                      const SizedBox(height: 16),
                      Text('No items found', 
                        style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return ItemCard(item: item); // Use custom card widget
                  },
                ),
    );
  }
}
```

## Verification Checklist for Each Screen

- [ ] All imports present
- [ ] Model/Service type-safe
- [ ] Loading states working
- [ ] Error handling present
- [ ] Empty state message shown
- [ ] Data displays correctly
- [ ] Colors match theme
- [ ] Responsive layout
- [ ] No console errors
- [ ] Tested on device

## Resources

- **Web App Component Reference:** mental_health_frontend/src/pages/
- **Backend API Docs:** Postman collection in mental_health_backend/postman/
- **Theme Colors:** lib/config/theme_config.dart
- **Models:** lib/models/user_model.dart, appointment_model.dart, etc.
- **Services:** lib/services/ directory
