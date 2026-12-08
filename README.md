# Smart Inventory Management App

A beginner-friendly, offline-first **Smart Inventory Management** Android application built with **Flutter**, **Dart**, **SQLite (`sqflite`)**, **Mobile Scanner (`mobile_scanner`)**, and **FL Chart (`fl_chart`)**.

## Features
- **Dashboard**: Total products, total stock, low-stock alerts, inventory value, and top-5 stock bar chart.
- **Product Management**: Add, edit, delete, search by name/category/barcode, and quick `+1`/`-1` stock updates (preventing negative stock).
- **Barcode / QR Scanner**: Scan product barcodes with the camera, update stock immediately, or add a new product pre-filled with the scanned barcode.
- **Low Stock Alerts**: Highlights products at or below their minimum stock threshold.
- **Inventory Analytics**: Category-wise stock bar chart and breakdown.
- **Settings**: Load sample demo products or clear all local SQLite data.

## Setup & Run Commands
```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run on connected Android device or emulator
flutter run

# 3. Build release APK
flutter build apk --release
```

> **Note**: If `android/` is not yet generated, run `flutter create --platforms=android .` in this folder, then add `<uses-permission android:name="android.permission.CAMERA" />` inside `android/app/src/main/AndroidManifest.xml`.

## Testing Checklist
- [ ] Add a product with valid details and verify it persists after app restart.
- [ ] Edit product price, quantity, and minimum stock.
- [ ] Decrement stock to `0` and verify negative stock is blocked.
- [ ] Search products by name, category, and barcode.
- [ ] Scan a barcode on a physical Android device (camera permission granted).
- [ ] Verify low-stock badge appears when `quantity <= minimumStock`.

## LinkedIn Project Description
> Built a **Smart Inventory Management Android App** using **Flutter, Dart, and SQLite (`sqflite`)**! Designed for small shop owners, it features real-time stock tracking, barcode/QR scanning (`mobile_scanner`), low-stock alerts, and category-wise inventory analytics (`fl_chart`)—all working offline with local persistence.

## Screenshots Checklist
- [ ] Dashboard (summary cards + stock chart + low-stock alerts)
- [ ] Products List (search bar + low-stock badge + +/- controls)
- [ ] Add/Edit Product Form
- [ ] Barcode Scanner View
- [ ] Analytics Screen (category-wise chart)
- [ ] Settings Screen
