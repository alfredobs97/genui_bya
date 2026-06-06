# 🌌 GenUI in Flutter: City Explorer AI

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.44.0-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter Badge"/>
  <img src="https://img.shields.io/badge/Dart-3.12.0-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart Badge"/>
  <img src="https://img.shields.io/badge/GenUI-0.9.0-4B32C3?style=for-the-badge" alt="GenUI Badge"/>
  <img src="https://img.shields.io/badge/A2UI_Protocol-Standard-orange?style=for-the-badge" alt="A2UI Badge"/>
  <img src="https://img.shields.io/badge/AI-Gemini-7B1FA2?style=for-the-badge" alt="Gemini Badge"/>
</p>

Welcome to **City Explorer AI**, an interactive showcase designed to demonstrate the capabilities of **Generative UI (GenUI)** using Flutter and Google Gemini. 

Rather than sending traditional, static text responses, the AI agent in this application streams **live, fully interactive native widgets** on the fly. The user can interact with them directly, triggering actions and updating the app's state in real time.

---

## 🚀 Presentation Slides

To follow along with the concepts, architectural patterns, and slides associated with this codebase, please check out:

> 📖 **[Presentation Slides: GenUI in Flutter](https://docs.google.com/presentation/d/1wSebN40BVHuI0qRkBF3c6sPV-H28tgX08RCFJbpuTh8/edit?usp=sharing)**

---

## ✨ Features

- **⚡ Real-Time Dynamic Rendering**: Watch UI elements build themselves dynamically as the LLM stream is decoded.
- **🔄 Two-Way Interactive Loop (A2UI)**: Widgets aren't static; user taps on dynamic widgets (e.g., selecting map pins) trigger events sent back to the LLM context.
- **🎨 Custom Catalog Schema**: Robust JSON schema definitions validating AI output structure before compile/rendering.
- **📱 Premium Glassmorphism UI**: High-end bottom drawer and scrollable canvas adopting Material 3 design systems.
- **🛠️ Fully Extensible**: Easily add your own custom widgets to the catalog using simple Dart models.

---

## 🔮 Core Concepts

### 📦 The Flutter `genui` Package
This application is built using the [`genui`](https://pub.dev/packages/genui) package for Flutter. It acts as the orchestration framework that:
1. Validates generated JSON schemas against defined constraints.
2. Synchronizes conversation threads with the active visual surface state.
3. Decodes AI responses directly into live Flutter widgets.

### ⚡ Genkit
This project integrates with [Genkit](https://genkit.dev/) (using the Dart/Flutter [`genkit`](https://pub.dev/packages/genkit) and [`genkit_google_genai`](https://pub.dev/packages/genkit_google_genai) integrations) as the AI orchestration framework:
* It provides structured output generation, ensuring the LLM response complies with our widget schemas.
* It manages prompt flows, tool calling, and model invocation under the hood.

### 🌐 The A2UI (Agent-to-User Interface) Protocol
At the core of the dynamic interactivity is the [A2UI Protocol](https://github.com/a2ui/a2ui), an open-source standard for defining declarative communication contracts between intelligent AI agents and graphical client applications.

For specifications, schema definitions, and implementation guides, refer to the official [A2UI Documentation](https://github.com/a2ui/a2ui) and the [A2UI Homepage](https://a2ui.org/).

---

## 🏗️ Architecture & Key Components

The codebase is organized cleanly to separate layout rendering, catalog declarations, and transport layers.

```
lib/
├── genui/
│   ├── catalog/
│   │   ├── custom_catalog.dart     <-- Registry mapping JSON structures to Flutter Widgets
│   │   └── widgets/                <-- Catalog of custom dynamic components
│   └── transport/
│       └── gemini_transport.dart   <-- AI prompt execution & GenUI JSON stream adapters
├── ui/
│   └── widgets/
│       ├── city_explorer_view.dart <-- Main page container & interactive canvas layout
│       └── welcome_genui_widget.dart
└── main.dart                       <-- App initialization & logging setup
```

### 🧭 Key Components Map

1. **The Canvas**: [`lib/ui/widgets/city_explorer_view.dart`](lib/ui/widgets/city_explorer_view.dart)  
   Implements the split-screen design. The top pane displays the dynamically generated `Surface` list, and the bottom drawer handles text-based inputs.
2. **The Catalog**: [`lib/genui/catalog/custom_catalog.dart`](lib/genui/catalog/custom_catalog.dart)  
   Acts as the central registry. If the LLM generates a widget name matching an entry here (with validated fields), the catalog instantiates the widget.
3. **The Adapter**: [`lib/genui/transport/gemini_transport.dart`](lib/genui/transport/gemini_transport.dart)  
   Integrates Gemini API streaming with the `genui` layout decoder.

---

## 🎨 Catalog of Custom Widgets

| Widget Name | Capabilities | Schema Requirements |
| :--- | :--- | :--- |
| **`CityHeroWidget`** | Cover banner, catchphrase, weather badge | `cityName`, `description`, `temperature`, `imageUrl` |
| **`HighlightCarouselWidget`** | Swipeable card list of spots with category & ratings | `title`, list of `items` |
| **`ItineraryTimelineWidget`** | Vertical timeline displaying dynamic daily steps | `title`, list of `steps` |
| **`InteractiveMapPlaceholderWidget`** | Custom coordinate canvas rendering pins with tap events | `title`, list of `pins` (`x`, `y` coordinates) |
| **`WeatherForecastWidget`** | 3-day temperature forecast with dynamic status icons | `title`, list of `forecast` entries |
| **`QuickStatsWidget`** | Summary grid of local currency, language, and population | `title`, list of `stats` |
| **`LocalTipsWidget`** | Highlighted panels showcasing safety, transit, or food tips | `title`, list of `tips` |

---

## 🛠️ Getting Started

Follow these steps to run the City Explorer AI demo on your system:

### 1. Prerequisites
- **Flutter SDK**: Ensure you have Flutter version `3.44.0` or newer configured on your system.
- **FVM (Optional)**: If using Flutter Version Management, run commands prefixed with `fvm`.

### 2. Install Dependencies
Run the command below in the project root folder:
```bash
flutter pub get
```

### 3. API Key Setup & Configuration
The project is configured to read the API Key from Dart compilation definitions (`--dart-define`).

#### Option A: Running from VS Code (Recommended)
The project comes with a pre-configured `.vscode/launch.json` that sets up the API key:
1. Open `.vscode/launch.json`
2. Update the `API_KEY` configuration under the desired launch profile:
   ```json
   "args": [
     "--dart-define=API_KEY=YOUR_GEMINI_API_KEY_HERE"
   ]
   ```
3. Run or debug using the selected configuration.

#### Option B: Running from Terminal
If you run via the Flutter CLI, inject the key directly as a definition:
```bash
flutter run --dart-define=API_KEY="YOUR_GEMINI_API_KEY_HERE"
```

---

## 🔌 Extending the Catalog

Adding a new custom widget to the catalog is simple and follows a three-step pattern:

### Step 1: Create your Custom Widget
Build a normal Flutter widget (e.g., `lib/genui/catalog/widgets/reviews_list_widget.dart`).

### Step 2: Define Schema & Register in Catalog
Open [`lib/genui/catalog/custom_catalog.dart`](lib/genui/catalog/custom_catalog.dart) and add a new `CatalogItem`:

```dart
CatalogItem(
  name: 'ReviewsListWidget',
  dataSchema: s.S.object(
    properties: {
      'title': s.S.string(),
      'reviews': s.S.list(
        items: s.S.object(
          properties: {
            'author': s.S.string(),
            'content': s.S.string(),
            'rating': s.S.number(),
          },
          required: ['author', 'content', 'rating'],
        ),
      ),
    },
    required: ['title', 'reviews'],
  ),
  widgetBuilder: (context) {
    final data = context.data as Map<String, dynamic>;
    // Build and return your widget using the parsed JSON data...
    return ReviewsListWidget(
      title: data['title']?.toString() ?? 'Reviews',
      reviews: parseReviews(data['reviews']),
    );
  },
)
```

### Step 3: Prompt the AI Agent
Prompt the app: *"Show me the reviews for Marbella"* and the Gemini LLM will automatically generate the `ReviewsListWidget` payload, rendering it in the Flutter layout engine!

## 👨‍💻 About the Author

<table align="center">
  <tr>
    <td align="center">
      <img src="https://lh3.googleusercontent.com/d/1RzhdixZFzmm_-KTwnS-vQX0xq0Ieb0R6" width="300px;" alt="Alfredo Bautista"/><br />
      <sub><b>Alfredo Bautista</b></sub><br />
      <b>Google Developer Expert</b><br />
      <i>Flutter & Dart</i>
    </td>
  </tr>
</table>

<div align="center">

[![Portfolio](https://img.shields.io/badge/Portfolio-Visit%20Website-9C27B0?style=for-the-badge&logo=google-chrome&logoColor=white)](https://alfredo-bautista-portfolio.web.app/)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/alfredo-bautista-santos-179b2b105/)

</div>

---
<div align="center">
Built with 💙 and ☕ by a Flutter GDE.
</div>

