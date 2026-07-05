# Samsung One UI 9 Beta Color & Design Guide for App Developers

This guide provides the design principles, updated color tokens, and implementation code required to optimize your application for the newly launched **Samsung One UI 9 Beta (Android 17)** design language.

---

## 1. Core Visual Enhancements in One UI 9
The One UI 9 Beta evolves Samsung's design language by focusing on modular flexibility, glanceable information, and high-visibility feedback.

*   **Modular Containers:** Elements are housed in distinct, heavily rounded shapes (`26dp` to `28dp` corner radius) that visually separate data.
*   **Real-Time Status Indicators:** Visual anchors (like the new location transparency system) use vivid, high-saturation accents to capture immediate user attention.
*   **Depth through Layering:** Surfaces use sophisticated contrast mapping instead of heavy drop shadows to create a clean, modern hierarchy.

---

## 2. The Color System (One UI 9 Beta Spec)
One UI 9 refines the system palette to support advanced Material You dynamic tinting while introducing strict semantic colors for privacy and security notifications.

### System Token Map

| Token Name | Light Mode Hex | Dark Mode Hex | UI Application & Context |
| :--- | :--- | :--- | :--- |
| `color_ui9_bg_main` | `#F4F4F9` | `#0E0E10` | Ultra-clean primary canvas background |
| `color_ui9_card_surface` | `#FFFFFF` | `#1A1A1E` | Modular containers, floating components |
| `color_ui9_brand_accent` | `#0B66FF` | `#4D94FF` | Updated high-clarity Samsung Interactive Blue |
| `color_ui9_privacy_blue` | `#00D2FF` | `#00E5FF` | System location/transparency marker accent |
| `color_ui9_text_main` | `#111115` | `#F5F5F7` | Headers, heavy body titles, focused text |
| `color_ui9_text_muted` | `#767680` | `#92929A` | Explanatory captions, unselected state labels |
| `color_ui9_threat_red` | `#DF2020` | `#FF4D4D` | Malicious app blocking and high-risk alerts |

---

## 3. Dark Mode & High-Contrast Adaptation
To align with One UI 9 Beta standards, your dark theme must prioritize readability and reduce eye strain:
*   **Pure Black Exclusion:** True black (`#000000`) is avoided on primary surfaces to mitigate OLED motion smearing. 
*   **Security & Alert Callouts:** Destructive action components or threat indicators (`color_ui9_threat_red`) must maintain a minimum contrast ratio of 4.5:1 against the `#1A1A1E` card surface layer.

---

## 4. Platform Implementation Examples

### Android (Jetpack Compose)
Add these color mappings directly into your Compose `Theme.kt` file to match the One UI 9 environment:

```kotlin
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.ui.graphics.Color

val OneUI9BetaLightColors = lightColorScheme(
    background = Color(0xFFF4F4F9),
    surface = Color(0xFFFFFFFF),
    primary = Color(0xFF0B66FF),
    secondary = Color(0xFF00D2FF),
    error = Color(0xFFDF2020),
    onBackground = Color(0xFF111115),
    onSurface = Color(0xFF767680)
)

val OneUI9BetaDarkColors = darkColorScheme(
    background = Color(0xFF0E0E10),
    surface = Color(0xFF1A1A1E),
    primary = Color(0xFF4D94FF),
    secondary = Color(0xFF00E5FF),
    error = Color(0xFFFF4D4D),
    onBackground = Color(0xFFF5F5F7),
    onSurface = Color(0xFF92929A)
)
```

### Flutter
Inject these color schemas into your root `MaterialApp` widget to align your cross-platform interface with the latest beta styling:

```dart
import 'package:flutter/material.dart';

final ThemeData oneUI9BetaLightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: const Color(0xFFF4F4F9),
  cardColor: const Color(0xFFFFFFFF),
  primaryColor: const Color(0xFF0B66FF),
  indicatorColor: const Color(0xFF00D2FF),
  errorColor: const Color(0xFFDF2020),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFF111115)),
    bodyMedium: TextStyle(color: Color(0xFF767680)),
  ),
);

final ThemeData oneUI9BetaDarkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF0E0E10),
  cardColor: const Color(0xFF1A1A1E),
  primaryColor: const Color(0xFF4D94FF),
  indicatorColor: const Color(0xFF00E5FF),
  errorColor: const Color(0xFFFF4D4D),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Color(0xFFF5F5F7)),
    bodyMedium: TextStyle(color: Color(0xFF92929A)),
  ),
);
```

---

## 5. UI Design Validation Checklist
- [ ] Containers use a distinct **26dp - 28dp squircle border radius**.
- [ ] Live privacy notifications hook into the `color_ui9_privacy_blue` family.
- [ ] Main actions, inputs, and interactive lists are strictly laid out in the lower two-thirds of the layout to optimize **One UI Reachability**.
