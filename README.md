# 📸 Instagram Feed UI Clone

Welcome to the **Instagram Feed UI Clone**, a pixel-perfect recreation of the Instagram home feed built with Flutter. This project was developed as part of a UI/UX challenge, focusing on high visual fidelity, clean architecture, and optimal performance.

---

## ✨ Features

- **Stories Tray**: Instagram-style circular story avatars with gradient rings.
- **Responsive UI**: Adapts smoothly to different screen sizes.
- **Infinite Scrolling Feed**: Lazy loading of posts as the user scrolls.
- **Shimmer Loading**: Elegant shimmer loading skeleton while fetching network posts.
- **Carousel Posts**: Support for multi-image posts with swipeable carousels.
- **Pinch-to-Zoom**: Interactive pinch-to-zoom gestures for images.
- **Interactive Toggles**: Local state management for Like ❤️ and Save 🔖 interactions.
- **Custom Snackbars**: Non-intrusive snackbars for unimplemented actions (e.g., messages, comments).
- **Optimized Loading**: Uses `cached_network_image` for fast, efficient image rendering.

---

## 🏗 Architecture

This project adopts a clean architecture pattern to ensure maintainability and separation of concerns.

**Riverpod** is utilized for robust, compile-safe state management, enabling seamless infinite scrolling, local UI updates (like toggles), and dependency injection.

The codebase is separated into distinct layers:
- `models/`: Data classes representing posts, users, and other entities.
- `providers/`: Riverpod providers managing state, data-fetching, and business logic.
- `widgets/`: Reusable, modular UI components (e.g., `PostWidget`, `StoryTray`).
- `services/` (or repository layer): Mock networks and data-fetching logic simulating API latency.

---

## 📂 Project Structure

```text
lib/
├── models/       # Data structures
├── providers/    # State management and business logic
├── utils/        # Helpers, constants, and dummy data
├── widgets/      # Reusable UI components
└── main.dart     # Application entry point
```

---

## 🛠 Technologies Used

- **Flutter** 💙
- **Dart** 🎯
- **Riverpod** 🌊 (State Management)
- **CachedNetworkImage** 🖼 (Image caching & optimization)
- **Shimmer** ✨ (Loading skeletons)

---

## 🚀 How to Run the Project

Follow these steps to run the application on your local machine:

1. **Clone the repository:**
   ```bash
   git clone <repo_url>
   ```

2. **Navigate into the project directory:**
   ```bash
   cd project_name
   ```

3. **Fetch the dependencies:**
   ```bash
   flutter pub get
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

---

## 🎥 Demo

<!-- Insert your screen recording or Loom link below -->
[Watch the Demo Video Here](#)

---

## 📱 Screenshots

| Home Feed | Shimmer Loading | Carousel Post |
|:---:|:---:|:---:|
| ![Home Feed Placeholder](insert_image_link_here) | ![Shimmer Placeholder](insert_image_link_here) | ![Carousel Placeholder](insert_image_link_here) |

---

## 📝 Assignment Context

This project was intentionally built for a Flutter UI challenge. The core requirements were to deliver a **pixel-perfect replica** of the Instagram feed featuring advanced UX elements such as shimmer loading, list pagination, and interactive gestures (like pinch-to-zoom) all while maintaining a highly expressive, clean, and well-structured codebase.
