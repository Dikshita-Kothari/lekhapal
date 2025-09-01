# Invoice Generator Flutter Screens

This directory contains Flutter screens and components designed to match the HTML invoice generator app design. The implementation follows the same UI/UX patterns, animations, and theming as the original HTML version.

## 🎨 Design Features

### Theme System
- **Colors**: Exact color matches from HTML CSS variables
- **Gradients**: 135-degree gradients matching HTML design
- **Typography**: Roboto font family with proper weights
- **Spacing**: Consistent spacing system
- **Border Radius**: Matching border radius values
- **Shadows**: Light and dark theme shadow variations

### Animations
- **Splash Screen**: Logo pulse animation with text fade-in
- **Button Interactions**: Scale and press animations
- **Card Hover Effects**: Elevation and translation effects
- **Screen Transitions**: Fade and slide animations
- **Staggered Animations**: Sequential card appearances

### Components
- **AppButton**: Primary/secondary buttons with gradients
- **AppHeader**: Navigation header with theme toggle
- **DashboardCard**: Interactive cards with hover effects
- **ListItem**: Consistent list item design
- **StatusChip**: Color-coded status indicators
- **AppInput**: Form inputs with focus animations
- **FloatingActionButton**: Gradient FAB with scale animation

## 📱 Screens Included

### Authentication
- **SplashScreen**: Animated logo with app branding
- **LoginScreen**: Email/password login with validation
- **RegisterScreen**: User registration form

### Main Application
- **DashboardScreen**: Stats cards and navigation grid
- **ClientListScreen**: Searchable client list with filters
- **ProfileScreen**: User profile with stats
- **AnalyticsScreen**: KPI cards and chart placeholders
- **TaxSettingsScreen**: Tax rate management

## 🚀 Usage

### Running the App
```dart
import 'package:flutter/material.dart';
import 'lib/app/new/invoice_app.dart';

void main() {
  runApp(const InvoiceApp());
}
```

### Theme Usage
```dart
// Access theme colors
Color textColor = AppTheme.getTextColor(context);
Color cardColor = AppTheme.getCardColor(context);

// Use gradients
Container(
  decoration: BoxDecoration(
    gradient: AppTheme.primaryGradient,
  ),
)
```

### Component Usage
```dart
// Primary button
AppButton(
  text: 'Sign In',
  onPressed: () => {},
  type: AppButtonType.primary,
)

// Dashboard card
DashboardCard(
  icon: '👥',
  title: 'Clients',
  subtitle: 'Manage your clients',
  gradient: AppTheme.primaryGradient,
  onTap: () => {},
)

// Input field
AppInput(
  label: 'Email',
  hint: 'Enter your email',
  validator: (value) => value?.isEmpty == true ? 'Required' : null,
)
```

## 🎯 Key Features

### Responsive Design
- Adaptive grid layouts for different screen sizes
- Mobile-first approach with tablet/desktop optimizations
- Flexible component sizing

### Accessibility
- Proper semantic labeling
- Color contrast compliance
- Focus management
- Screen reader support

### State Management
- Local state management with StatefulWidget
- Consistent data flow patterns
- Form validation handling

### Navigation
- Named route navigation
- Parameter passing between screens
- Back button handling

## 🛠 Customization

### Adding New Screens
1. Create screen file in appropriate directory
2. Follow existing naming convention
3. Implement consistent header and theming
4. Add route to `invoice_app.dart`

### Modifying Theme
1. Update colors in `app_theme.dart`
2. Adjust gradients and shadows
3. Modify spacing and typography
4. Test in both light and dark modes

### Adding Components
1. Create component in `/components` directory
2. Follow existing animation patterns
3. Implement theme-aware styling
4. Add proper documentation

## 📁 File Structure

```
lib/app/new/
├── components/           # Reusable UI components
│   ├── app_button.dart
│   ├── app_header.dart
│   ├── dashboard_card.dart
│   ├── list_item.dart
│   ├── status_chip.dart
│   ├── app_input.dart
│   └── floating_action_button.dart
├── screens/             # Application screens
│   ├── auth/
│   ├── dashboard/
│   ├── clients/
│   ├── profile/
│   ├── analytics/
│   └── tax_settings/
├── theme/               # Theme and styling
│   └── app_theme.dart
├── invoice_app.dart     # Main app widget
└── README.md           # This file
```

## 🎨 Color Palette

### Primary Colors
- **Primary Gradient**: #667eea → #764ba2
- **Secondary Gradient**: #f093fb → #f5576c
- **Success Gradient**: #4facfe → #00f2fe
- **Warning Gradient**: #fa709a → #fee140
- **Tax Gradient**: #10b981 → #059669

### Status Colors
- **Paid/Active**: #d1fae5 background, #065f46 text
- **Pending**: #fef3c7 background, #92400e text
- **Overdue**: #fee2e2 background, #991b1b text

### Theme Colors
#### Light Mode
- **Background**: #f8fafc
- **Card**: #ffffff
- **Text Primary**: #1a202c
- **Text Secondary**: #718096
- **Border**: #e2e8f0

#### Dark Mode
- **Background**: #1a202c
- **Card**: #2d3748
- **Text Primary**: #f7fafc
- **Text Secondary**: #a0aec0
- **Border**: #4a5568

## 🔄 Animation Timings

- **Fast**: 200ms (button presses, quick interactions)
- **Medium**: 300ms (screen transitions, card hovers)
- **Slow**: 500ms (complex animations, page loads)

## 📝 Notes

- All screens are designed to be pixel-perfect matches to the HTML version
- Animations and interactions maintain the same feel as the web version
- The theme system supports both light and dark modes
- Components are designed for reusability across the application
- Code follows Flutter best practices and conventions

## 🔧 Requirements

- Flutter SDK 3.0 or higher
- Dart 2.17 or higher
- Material Design 3 support

## 🤝 Contributing

When adding new features:
1. Maintain consistency with existing design patterns
2. Follow the established theming system
3. Add proper animations for interactions
4. Test in both light and dark modes
5. Update this README if adding new components or screens
