import 'package:flutter/material.dart';

// ============================================================================
// COLORS - All app colors in one place
// ============================================================================
class AppColors {
  // Blue Theme (Worker/Company)
  static const blue = Color(0xFF3498DB);
  static const blueMedium = Color(0xFF2980B9);
  static const blueDark = Color(0xFF1F618D);
  
  // Green Theme (User)
  static const green = Color(0xFF2ECC71);
  static const greenMedium = Color(0xFF27AE60);
  static const greenDark = Color(0xFF229954);
  
  // Purple Theme (Admin)
  static const purple = Color(0xFF9B59B6);
  static const purpleMedium = Color(0xFF8E44AD);
  static const purpleDark = Color(0xFF6C3483);
  
  // Orange (Pending/Warning)
  static const orange = Color(0xFFF39C12);
  static const orangeDark = Color(0xFFE67E22);
  
  // Red (Error/Decline)
  static const red = Color(0xFFE74C3C);
  
  // Gray (Text/Borders)
  static const textDark = Color(0xFF2C3E50);
  static const textGray = Color(0xFF95A5A6);
  static const borderGray = Color(0xFFECF0F1);
  
  // Background
  static const white = Colors.white;
  static const transparent = Colors.transparent;
}

// ============================================================================
// TEXT STYLES - All text styles
// ============================================================================
class AppTextStyles {
  // Page Titles
  static const pageTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w900,
    color: Colors.white,
  );
  
  // Card Titles
  static const cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );
  
  // Body Text
  static const bodyText = TextStyle(
    fontSize: 13,
    color: AppColors.textDark,
  );
  
  static const bodyTextBold = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );
  
  // Small Text
  static const smallText = TextStyle(
    fontSize: 11,
    color: AppColors.textGray,
  );
  
  static const smallTextBold = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.textGray,
  );
  
  // Button Text
  static const buttonText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );
  
  // Badge Text
  static const badgeText = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
  
  // Tab Text
  static TextStyle tabText(bool active) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: active ? AppColors.blue : Colors.white,
  );
  
  // Expand Button Text
  static const expandText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: AppColors.blue,
  );
}

// ============================================================================
// GRADIENTS - Reusable gradients
// ============================================================================
class AppGradients {
  // Blue Gradient (Worker/Company)
  static const blueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.blue, AppColors.blueMedium, AppColors.blueDark],
  );
  
  // Green Gradient (User)
  static const greenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.green, AppColors.greenMedium, AppColors.greenDark],
  );
  
  // Purple Gradient (Admin)
  static const purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.purple, AppColors.purpleMedium, AppColors.purpleDark],
  );
  
  // Orange Gradient (Pending cards)
  static const orangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.orange, AppColors.orangeDark],
  );
  
  // Green Badge Gradient
  static const greenBadgeGradient = LinearGradient(
    colors: [AppColors.green, AppColors.greenMedium],
  );
}

// ============================================================================
// DECORATIONS - Box decorations
// ============================================================================
class AppDecorations {
  // Card Decoration (White cards with shadow)
  static final cardDecoration = BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
  
  // Large Card Decoration (16px radius)
  static final cardDecorationLarge = BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );
  
  // Search Bar Decoration
  static final searchBarDecoration = BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
  
  // Tab Decoration (Active/Inactive)
  static BoxDecoration tabDecoration(bool active) => BoxDecoration(
    color: active ? AppColors.white : AppColors.white.withOpacity(0.2),
    borderRadius: BorderRadius.circular(20),
  );
  
  // Icon Container (Colored background)
  static BoxDecoration iconContainer(Color color) => BoxDecoration(
    color: color.withOpacity(0.1),
    borderRadius: BorderRadius.circular(12),
  );
  
  // Expand Button Decoration
  static final expandButtonDecoration = BoxDecoration(
    color: AppColors.blue.withOpacity(0.1),
    borderRadius: const BorderRadius.vertical(
      bottom: Radius.circular(12),
    ),
  );
  
  // Badge Decoration
  static BoxDecoration badgeDecoration(Color color) => BoxDecoration(
    gradient: LinearGradient(colors: [color, color.withOpacity(0.8)]),
    borderRadius: BorderRadius.circular(12),
  );
  
  // Points Badge Decoration (Green gradient)
  static final pointsBadgeDecoration = BoxDecoration(
    gradient: AppGradients.greenBadgeGradient,
    borderRadius: BorderRadius.circular(12),
  );
}

// ============================================================================
// SPACING - Padding and Margins
// ============================================================================
class AppSpacing {
  // Padding
  static const paddingAll16 = EdgeInsets.all(16);
  static const paddingAll20 = EdgeInsets.all(20);
  static const paddingHorizontal20 = EdgeInsets.symmetric(horizontal: 20);
  static const paddingVertical8 = EdgeInsets.symmetric(vertical: 8);
  static const paddingSymmetric = EdgeInsets.symmetric(horizontal: 20, vertical: 8);
  
  // Card Padding
  static const cardPadding = EdgeInsets.all(16);
  static const cardPaddingLarge = EdgeInsets.all(20);
  
  // Margins
  static const marginBottom12 = EdgeInsets.only(bottom: 12);
  static const marginBottom16 = EdgeInsets.only(bottom: 16);
  static const marginHorizontal6 = EdgeInsets.symmetric(horizontal: 6);
  
  // Button Padding
  static const buttonPadding = EdgeInsets.symmetric(vertical: 14);
  static const smallButtonPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 6);
  static const tabPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 8);
}

// ============================================================================
// BORDER RADIUS - Reusable radius values
// ============================================================================
class AppRadius {
  static final radius8 = BorderRadius.circular(8);
  static final radius12 = BorderRadius.circular(12);
  static final radius16 = BorderRadius.circular(16);
  static final radius20 = BorderRadius.circular(20);
  
  static const radiusBottomOnly = BorderRadius.vertical(
    bottom: Radius.circular(12),
  );
}

// ============================================================================
// SIZES - Common sizes
// ============================================================================
class AppSizes {
  // Icon Sizes
  static const iconSmall = 16.0;
  static const iconMedium = 20.0;
  static const iconLarge = 24.0;
  
  // Spacing
  static const spacing4 = 4.0;
  static const spacing8 = 8.0;
  static const spacing12 = 12.0;
  static const spacing16 = 16.0;
  static const spacing20 = 20.0;
  
  // Divider
  static const dividerHeight = 1.0;
}