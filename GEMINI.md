# 🌌 Gemini & GenUI Workspace Structure

This document outlines the directory structure, configuration settings, and key components of the **City Explorer AI** codebase, designed to serve as a quick guide for developers and AI agents working on this project.

---

## 📁 Directory Tree

```
genui_bya/
├── .agents/                    # Agent-specific configurations and custom skills
│   └── skills/
│       └── flutter-fvm/        # Custom skill forcing Antigravity/Gemini to use FVM
│           └── SKILL.md
├── .fvm/                       # Flutter Version Management configuration files
├── .vscode/                    # VS Code launch and run profiles
├── assets/                     # Icons, static images, and launcher assets
├── lib/                        # Flutter application source code
│   ├── genui/                  # GenUI core adapter layers and catalog definitions
│   │   ├── catalog/            # Catalog registry and dynamic components
│   │   │   ├── widgets/        # Collection of custom catalog widgets
│   │   │   │   ├── city_hero_widget.dart
│   │   │   │   ├── highlight_carousel_widget.dart
│   │   │   │   ├── interactive_map_placeholder_widget.dart
│   │   │   │   ├── itinerary_timeline_widget.dart
│   │   │   │   ├── local_tips_widget.dart
│   │   │   │   ├── quick_stats_widget.dart
│   │   │   │   ├── template_custom_widget.dart  <-- New blank reference placeholder
│   │   │   │   └── weather_forecast_widget.dart
│   │   │   └── custom_catalog.dart             <-- Maps LLM JSON payloads to widgets
│   │   └── transport/          # Connection/decoding layer for Gemini stream
│   │       └── gemini_transport.dart           # Genkit/Gemini LLM prompt & execution
│   ├── ui/                     # UI components, layout views, and styling
│   │   └── widgets/
│   │       ├── city_explorer_view.dart         # Main visual split-canvas and chat drawer
│   │       └── welcome_genui_widget.dart       # Welcome screen shown before visual render
│   └── main.dart               # App entry point, logging setup, and root widget
├── pubspec.yaml                # Package metadata, dependencies, and Flutter configurations
└── README.md                   # Main client-facing guide, setup options, and GDE details
```

---

## 🛠️ Key Architectural Components

### 1. GenUI Catalog (`lib/genui/catalog/`)
This folder acts as the bridge registry. If the LLM generates a component whose name matches one registered in `CityExplorerCatalog.customCatalog` (inside `custom_catalog.dart`), and satisfies the `dataSchema` restrictions:
- The catalog automatically matches the name and parses properties safely using `json_schema_builder`.
- It executes the `widgetBuilder` mapping, rendering the actual interactive Flutter widget inside the screen layout.

*   [custom_catalog.dart](lib/genui/catalog/custom_catalog.dart): Central registry where schemas and builders are defined.
*   [template_custom_widget.dart](lib/genui/catalog/widgets/template_custom_widget.dart): Blank starter template designed to help developers create new components quickly.

#### 📦 Custom Catalog Widgets Breakdown (`lib/genui/catalog/widgets/`)
Here is a comprehensive breakdown of all registered custom widgets and their data contracts:

1.  **`CityHeroWidget`** (Defined in [city_hero_widget.dart](lib/genui/catalog/widgets/city_hero_widget.dart))
    *   *Purpose:* Cover header displaying the destination name, a catchy slogan, current temperature, and a rich background image.
    *   *JSON Schema Properties:*
        *   `cityName` (String, required): The name of the target city.
        *   `description` (String, required): Catchy slogan or description.
        *   `temperature` (String, required): Current local temperature.
        *   `imageUrl` (String, required): High-quality cover photo URL.

2.  **`HighlightCarouselWidget`** (Defined in [highlight_carousel_widget.dart](lib/genui/catalog/widgets/highlight_carousel_widget.dart))
    *   *Purpose:* Swipeable carousel showcasing main attractions, restaurants, or experiences.
    *   *JSON Schema Properties:*
        *   `title` (String, required): Title of the section.
        *   `items` (List, required): List of attraction cards containing `title`, `imageUrl`, `rating` (Number), `category`, and `description`.
    *   *A2UI Event Loop:* Taps on card items dispatch `select_highlight` containing item title and category back to the AI.

3.  **`ItineraryTimelineWidget`** (Defined in [itinerary_timeline_widget.dart](lib/genui/catalog/widgets/itinerary_timeline_widget.dart))
    *   *Purpose:* Detailed daily schedule or timeline containing hours and activity notes.
    *   *JSON Schema Properties:*
        *   `title` (String, required): Itinerary title.
        *   `steps` (List, required): Ordered steps containing `time` (String), `title` (String), and `description` (String).

4.  **`InteractiveMapPlaceholderWidget`** (Defined in [interactive_map_placeholder_widget.dart](lib/genui/catalog/widgets/interactive_map_placeholder_widget.dart))
    *   *Purpose:* Visual coordinate grid mockup displaying pins on relative positions.
    *   *JSON Schema Properties:*
        *   `title` (String, required): Title of the map layout.
        *   `pins` (List, required): Pins containing `title`, `description`, `x` (Number, 0.0 to 1.0), and `y` (Number, 0.0 to 1.0).
    *   *A2UI Event Loop:* Taps on map pins dispatch `tap_map_pin` containing pin_title back to the AI.

5.  **`WeatherForecastWidget`** (Defined in [weather_forecast_widget.dart](lib/genui/catalog/widgets/weather_forecast_widget.dart))
    *   *Purpose:* 3-day temperature forecast table with condition icons mapping conditions like sun, rain, cloud, snow, or wind.
    *   *JSON Schema Properties:*
        *   `title` (String, required): Section header.
        *   `forecast` (List, required): Forecast rows containing `day`, `condition`, `tempHigh`, and `tempLow`.

6.  **`QuickStatsWidget`** (Defined in [quick_stats_widget.dart](lib/genui/catalog/widgets/quick_stats_widget.dart))
    *   *Purpose:* Summary details (currency, language, local time, population) organized in a clean 2x2 grid.
    *   *JSON Schema Properties:*
        *   `title` (String, required): Section title.
        *   `stats` (List, required): Fact items containing `label` and `value`.

7.  **`LocalTipsWidget`** (Defined in [local_tips_widget.dart](lib/genui/catalog/widgets/local_tips_widget.dart))
    *   *Purpose:* Dynamic local tips panel showing warnings, safety notices, local costs, or dining hints.
    *   *JSON Schema Properties:*
        *   `title` (String, required): Section title.
        *   `tips` (List, required): Tips list containing `category` and `tip`.

8.  **`TemplateCustomWidget`** (Defined in [template_custom_widget.dart](lib/genui/catalog/widgets/template_custom_widget.dart))
    *   *Purpose:* Minimal educational boilerplate for developers to learn how to add custom widgets to GenUI.
    *   *JSON Schema Properties:*
        *   `title` (String, required): Text payload to display.

---

### 2. Transport Adapters (`lib/genui/transport/`)
Handles raw network interactions and stream parsing.
*   [gemini_transport.dart](lib/genui/transport/gemini_transport.dart): Adapts Dart Genkit streaming to Gemini `gemini-3.1-flash-lite`, automatically constructing system prompts with the registered catalog schemas.
    *   *Prompt Configuration:* Instructs the model to act as a city tour guide and format responses in JSON representing the UI layout utilizing specific components (`CityHeroWidget`, `HighlightCarouselWidget`, `ItineraryTimelineWidget`, `InteractiveMapPlaceholderWidget`).
    *   *A2UI Event Adapter:* Converts incoming UI interaction events from the app into textual prompts appended to the AI chat history, forcing the model to adapt and regenerate the workspace view dynamically.

---

### 3. User Interface (`lib/ui/`)
Holds the layout canvas where dynamic components render.
*   [city_explorer_view.dart](lib/ui/widgets/city_explorer_view.dart): Features a draggable bottom drawer chat history alongside an auto-scrollable canvas that live-renders dynamic widget streams.
*   [welcome_genui_widget.dart](lib/ui/widgets/welcome_genui_widget.dart): The initial splash view displayed at app launch which presents sample prompts to guide the user's initial interaction.

---

## ⚙️ Workspace Configuration

### FVM (Flutter Version Management)
This project uses **FVM** to maintain a consistent Flutter environment.
*   **Rules for Agents:** When running any `flutter` or `dart` commands, the custom skill defined in [.agents/skills/flutter-fvm/SKILL.md](.agents/skills/flutter-fvm/SKILL.md) forces prefixing all command executions with `fvm`.

### Gemini API Key
To run the project locally, compile with a dart define argument containing the API key:
```bash
fvm flutter run --dart-define=API_KEY="YOUR_GEMINI_API_KEY_HERE"
```
Or use the launch configuration profiles defined in `.vscode/launch.json`.
