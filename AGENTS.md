# Agent Guidelines & Repository Conventions

## 🌐 Localization Workflow
When new localizations/locales are added or updated, **all** of the following must be updated together:
1. **App Content Translations**:
   - Add or update the corresponding locale JSON file in `assets/translations/` (used by `easy_localization`).
2. **Android Locales Config**:
   - Update Android's locale configuration at `android/app/src/main/res/xml/locales_config.xml` (and ensure it is referenced in `AndroidManifest.xml` via `android:localeConfig="@xml/locales_config"` if applicable).
3. **App Store & Play Store Metadata**:
   - Update store metadata, listings, release notes, and description texts for the new locale (e.g., in `fastlane/` or store listing assets).

---

## ✍️ Copywriting & String Consistency Guidelines
- **Consistent Terminology**: Maintain strict consistency across all strings and translation files. Never alternate between different words for the same concept (e.g., if a concept is named "Episode", do not use "Event" or "Entry" elsewhere when referring to the same thing).
- **Concise UI Text**: Keep text on UI elements, buttons, headers, tooltips, and dialogs **short, crisp, and direct**. Avoid long-winded or verbose wording.

---

## 🏗️ Technical Architecture
- **Framework**: Flutter (`>=3.6.0 <4.0.0`).
- **Localization**: `easy_localization` with JSON translation assets in `assets/translations/`.
- **Database / Persistence**: `drift` with `drift_flutter`.
