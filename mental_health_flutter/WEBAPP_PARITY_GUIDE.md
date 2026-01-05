# Flutter App - Web App Parity Implementation Guide

## Overview
Transform Flutter app to match web app exactly - same UI, same functionality, same data flow.

## Key Architecture Patterns from Web App

### 1. Data Fetching Pattern
Web App Uses:
```javascript
const res = await API.get(`/doctors?${query}`, { headers: authHeaders });
const newData = res.data.data || {};
```

Flutter Should Use:
```dart
final response = await _apiService.get(endpoint);
final data = response.data['data'] ?? response.data;
```

### 2. Search & Filter Pattern
Web App:
- Search term
- Specialization filter
- Experience filter (min/max)
- Pagination
- Sorting (createdAt, desc)

Flutter Should Implement:
- Same filters in each list screen
- Query parameter building
- Dynamic pagination

### 3. Component Structure
Web App Layout:
```
Header (Title + Search/Filters)
├─ Search Input
├─ Filter Dropdowns
└─ Sort Options
Content Grid/List
├─ Cards with doctor/counselor/item details
├─ Action buttons
└─ Booking/Contact options
Pagination
└─ Page numbers + Previous/Next
```

## Screen-by-Screen Implementation

### 1. Dashboard Screen
**Web Features:**
- User profile card (name, gender, age, concern, counselor)
- Session summary card
- Score display (Depression, Anxiety, Stress)
- Activities list
- Medications list
- "Explore Today" items (meditation, yoga, etc.)
- Doctor visits table
- Today's tasks
- Health radar chart
- Activity timeline

**Flutter Implementation:**
- Load real user data from `/api/patients/{id}`
- Load assessments from `/api/user/assessments`
- Load medications from `/api/prescriptions`
- Load appointments from `/api/appointments`
- Display in card-based layout

### 2. Doctors Screen
**Web Features:**
- Search by name
- Filter by specialization
- Filter by experience
- Grid layout showing:
  - Doctor image
  - Name
  - Specialization
  - Experience
  - Rating
  - Fee
  - "Book" button
- Pagination (9 items per page)

**Flutter Implementation:**
- `DoctorListScreen` with AppointmentService.getDoctors()
- Implement search controller
- Add filter dropdowns
- Display in grid (2 columns on mobile)
- Show "Book" button

### 3. Counselors Screen
**Similar to Doctors**
- `CounselorListScreen` with AppointmentService.getCounselors()
- Same layout and filtering

### 4. Appointments Screen
**Web Features:**
- Table/List showing:
  - Doctor/Counselor name
  - Appointment date
  - Time
  - Status (Scheduled, Completed, Cancelled)
  - Actions (Reschedule, Cancel, View)
- Filter by status
- Sort by date

**Flutter Implementation:**
- Load from `AppointmentService.getAppointments()`
- Show in list with cards
- Status badge colors
- Action buttons

### 5. Self Healing Submenu

#### Meditate
**Web:** Audio/video meditation sessions
**Flutter:**
- Load meditation content from backend
- Display audio player with timer
- Save progress

#### Feel the Motion
**Web:** Exercise guides
**Flutter:**
- Exercise videos/GIFs
- Step-by-step instructions

#### Gentle Self Talk
**Web:** Journaling prompts
**Flutter:**
- Daily prompts
- Save journal entries

#### Mood Tracker
**Web:** Track mood over time
**Flutter:**
- Daily mood logging
- Chart visualization
- Historical data

### 6. Games Screen
**Web Features:**
- Relaxing games collection
- Game cards with description
- Play button

**Flutter Implementation:**
- Load games from backend
- Grid layout
- Game detail screen

### 7. Medicines Screen
**Web Features:**
- Search medicines
- Filter by type
- List medicines with dosage
- Mark as taken

**Flutter Implementation:**
- Search functionality
- Medicine cards with details
- Dosage tracking

### 8. Prescriptions Screen
**Web Features:**
- List of prescriptions
- Doctor/Counselor name
- Date issued
- Medicines listed
- Download/View button

**Flutter Implementation:**
- Load from `/api/prescriptions`
- Show doctor info
- List medicines
- Download option

### 9. Chat Screen
**Already Implemented**
- Real-time chat with doctors/counselors
- Message history
- Send/receive functionality

### 10. Call History Screen
**Web Features:**
- Table of calls
- Duration
- Date/Time
- Call status
- Doctor/Counselor name

**Flutter Implementation:**
- Load from `CallService.getCallHistory()`
- Display in list
- Call details

### 11. Wallet Screen
**Web Features:**
- Wallet balance (prominent display)
- Transaction history
- Add money button
- Withdraw button
- Filter transactions

**Flutter Implementation:**
- Display balance prominently
- List transactions
- Add money flow
- Withdraw option

### 12. Profile Screen
**Web Features:**
- User information form
- Edit fields
- Upload profile picture
- Change password
- Save changes

**Flutter Implementation:**
- Display user info
- Edit mode
- Image upload
- Validation
- API save

## Design System Alignment

### Colors (ThemeConfig needs update)
Check web app's colors:
- Primary: Should match web theme
- Secondary: Accent colors
- Success/Error/Warning: Status colors

### Typography
Web uses:
- Sans-serif font (likely Poppins or similar)
- Various font weights for hierarchy

Flutter should use:
- Consistent font family
- Proper text hierarchy
- Matching sizes

### Spacing & Layout
Web uses:
- Grid system
- Responsive breakpoints
- Consistent padding/margins

Flutter should use:
- Consistent padding (16dp standard)
- Responsive layouts
- Card-based design

## API Endpoints Needed

```
# Already available
GET /api/doctors
GET /api/counselors
GET /api/patients/{id}
GET /api/appointments
GET /api/prescriptions
GET /api/calls
GET /api/wallet
GET /api/medicines
GET /api/games

# May need to implement
GET /api/user/assessments
GET /api/user/medications
POST /api/appointments (booking)
PUT /api/appointments/{id} (reschedule)
DELETE /api/appointments/{id} (cancel)
POST /api/wallet/add-money
```

## Implementation Priority

1. **High Priority** (Complete User Core Experience)
   - Doctors list with filters + pagination
   - Counselors list
   - Appointments management
   - Wallet display

2. **Medium Priority** (Personal Features)
   - Medicines/Prescriptions
   - Profile editing
   - Call history

3. **Low Priority** (Wellness Features)
   - Self Healing screens
   - Games
   - Mood tracker

## Testing Checklist

For each screen, verify:
- [ ] Data loads correctly from API
- [ ] Search/filter works properly
- [ ] Pagination works
- [ ] UI matches web app layout
- [ ] All buttons functional
- [ ] Error handling works
- [ ] Loading states show properly
- [ ] Empty states show appropriate message
