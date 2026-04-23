# Hanabank iOS Assignment (UIKit)

A simple iOS application built using Swift 5 and UIKit that displays a list of Pokémon cards with search, sorting, pagination, and detailed view support.

This project uses a free public API:
https://api.tcgdex.net/v2/en/cards

---

## Features

### Core Features
- Pokémon card list (grid layout)
- Pokémon detail screen with full information
- Infinite scroll (pagination, loads 8 items per page)
- Search Pokémon by name
- Sorting data by Ascending / Descending sort

### 🔍 Search & Filter
- Real-time search with debounce
- Supports partial query matching
- Query-based filtering handled via API parameters

## 🧱 Architecture
- MVVM (Model - View - ViewModel)
- Protocol-oriented networking layer
- Clean separation between UI and business logic

---

## 🛠 Tech Stack
- Swift 5
- UIKit (Programmatic UI)
- SnapKit (Auto Layout)
- URLSession (Networking)
- Combine (debounce handling)

---

## 📦 Dependency Manager
This project supports CocoaPods (if needed for future scaling).

No heavy third-party dependencies were required for core features.

---

## 🚀 Pagination Logic
- Each request loads 8 cards
- When user scrolls to bottom, next page is automatically fetched

---

## 🧠 Notes
- The API used differs from the original requirement but still fully supports:
  - card listing
  - search filtering
  - detailed card information
- UI and architecture are designed to be scalable and production-ready

---

## 📂 Project Structure
- ViewControllers
- ViewModels
- Networking Layer
- Models (DTO + Domain)
- Extensions / Utilities

---

## Highlight
- Fully programmatic UIKit UI (no storyboard)
- Clean MVVM separation
- Smooth pagination experience
- Lightweight and fast loading UI

---

## Submission
This project is submitted as part of an iOS technical assignment.

---

Some features may be simplified intentionally to maintain clarity of code structure.