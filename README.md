# Hanabank iOS Assignment (UIKit)

A production-ready iOS application built using Swift 5 and UIKit. The project meticulously observes **Clean Architecture**, **MVVM**, and **SOLID Principles** to display a grid of Pokémon cards with advanced filtering, modern sorting, seamless pagination, and detailed view support.

API provided by TCGdex: [https://api.tcgdex.net/v2/en/cards](https://api.tcgdex.net/v2/en/cards)

---

## 🌟 Highlights

- **Strict SOLID Principles**: High-level ViewControllers depend wholly on abstractions (Protocol-based ViewModels and Services) instead of concrete types, ensuring massive VCs are nonexistent and everything is unit-testable.
- **Protocol-Oriented**: Dependency injection is heavily utilized across the network layer and presentation layer (`PokemonListViewModelType`, `PokemonDetailViewModelType`).
- **Fully Programmatic UI**: Zero Storyboards. Layouts are strictly implemented programmatically using **SnapKit** to prevent merge conflicts and preserve design scalable maintainability.
- **Premium UX Enhancements**:
  - Image Loading States: Beautiful cross-dissolve fade animations with loader indicators for images rendering asynchronously.
  - Interactive Keyboard Dismissal: The UI easily drops keyboards out of the way when the user initiates a scroll. 

---

## 🔥 Features

### Core Features
- Pokémon card list (grid layout handling orientation adaptability)
- Pokémon detailed telemetry screen
- Seamless Infinite Scroll / Pagination (Loads 8 items per page asynchronously)

### 🔍 Search, Filter, & Sort
- **Quick Name Search**: A minimalist search bar providing real-time queries utilizing `Combine` (with debouncing capabilities) for rapid access.
- **Advanced Target Filtering**: Dedicated Modal Form (Bottom Sheet) providing precision API-driven filtering parameters:
  - `Pokemon Name`  
  - `Types`
  - `Evolves From`
- **Modern iOS UIMenu Sorting**: Sleek, native Apple standard dropdown `UIMenu` dynamically managing `ASC` and `DESC` sorting, with the capability to easily revert to "Default Off".

---

## 🧱 Architecture
- **MVVM (Model - View - ViewModel)**
- Dependency Injection (DI)
- Interface Segregation and Liskov Substitution
- Protocol-driven network components and controllers to restrict unwanted tightly-coupled logic flows.

---

## 🛠 Tech Stack
- **Swift 5**
- **UIKit** (Programmatic UI)
- **SnapKit** (Declarative Component Auto Layout)
- **URLSession** (Native Networking)
- **Combine** (Reactive flow for debounce and user input interactions)

---

## 📂 Project Structure
- `App/`: App initialization and Delegate flows.
- `Views/`: Purely declarative user interface components, views, and structural ViewControllers avoiding business logic.
- `ViewModels/`: Protocol-bound controllers storing state and applying strictly focused business, formatting, and routing logic.
- `Networking/`: Segregated and abstraction-heavy API managers handling image caches, URLSession tasks, and explicit `Cancellable` tracking.
- `Models/`: Data transfer objects (DTO), domain structs, and structured query trackers (`PokemonFilter`).

---

## 🚀 Pagination Logic
- Each request loads 8 specific cards securely payloaded into memory.
- Intercepts scroll layout via `willDisplay cell`, dispatching automated fetching requests natively mimicking "infinite scroll".
- Safeguarded edge cases prevent overlapping fetch duplicates.

---

## 🧠 Notes
- Some simplified models are intentionally isolated within structures to maintain the clarity of Clean Architecture.

---

## Submission
This project is submitted as part of a highly rigorous iOS technical assignment.