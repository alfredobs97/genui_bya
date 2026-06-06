import 'dart:developer' as dev;
import 'package:genui/genui.dart';
import 'package:json_schema_builder/json_schema_builder.dart' as s;
import 'widgets/city_hero_widget.dart';
import 'widgets/highlight_carousel_widget.dart';
import 'widgets/itinerary_timeline_widget.dart';
import 'widgets/interactive_map_placeholder_widget.dart';
import 'widgets/weather_forecast_widget.dart';
import 'widgets/quick_stats_widget.dart';
import 'widgets/local_tips_widget.dart';
import 'widgets/template_custom_widget.dart';

/// Catalog of custom components created for the City Explorer workshop.
class CityExplorerCatalog {
  static const String catalogId = 'cityExplorerCatalogId';
  static const String customCatalogId = 'cityExplorerCustomCatalogId';

  static Catalog get customCatalog => Catalog(_internalCatalog, catalogId: customCatalogId);

  static Catalog get basicCatalogWithCustom =>
      BasicCatalogItems.asCatalog().copyWith(catalogId: catalogId, newItems: _internalCatalog);

  static List<CatalogItem> get _internalCatalog => [
    // 1. CityHeroWidget
    CatalogItem(
      name: 'CityHeroWidget',
      dataSchema: s.S.object(
        properties: {
          'cityName': s.S.string(description: 'The name of the city.'),
          'description': s.S.string(
            description: 'A brief catchy slogan or description of the city.',
          ),
          'temperature': s.S.string(description: 'The current temperature of the city.'),
          'imageUrl': s.S.string(description: 'A high-quality background image URL.'),
        },
        required: ['cityName', 'description', 'temperature', 'imageUrl'],
      ),
      widgetBuilder: (context) {
        final data = context.data as Map<String, dynamic>;
        final cityName = data['cityName']?.toString() ?? 'Unknown City';
        dev.log('Building CityHeroWidget for: $cityName', name: 'CityExplorer.Catalog');
        return CityHeroWidget(
          cityName: cityName,
          description: data['description']?.toString() ?? '',
          temperature: data['temperature']?.toString() ?? '',
          imageUrl: data['imageUrl']?.toString() ?? '',
        );
      },
    ),

    // 2. HighlightCarouselWidget
    CatalogItem(
      name: 'HighlightCarouselWidget',
      dataSchema: s.S.object(
        properties: {
          'title': s.S.string(description: 'Title of the section (e.g., Must-Visit Places).'),
          'items': s.S.list(
            items: s.S.object(
              properties: {
                'title': s.S.string(),
                'imageUrl': s.S.string(),
                'rating': s.S.number(),
                'category': s.S.string(),
                'description': s.S.string(),
              },
              required: ['title', 'imageUrl', 'rating', 'category', 'description'],
            ),
          ),
        },
        required: ['title', 'items'],
      ),
      widgetBuilder: (context) {
        final data = context.data as Map<String, dynamic>;
        final rawItems = data['items'];
        final List<HighlightItem> items = [];
        
        if (rawItems is List) {
          for (final item in rawItems) {
            if (item is Map<String, dynamic>) {
              items.add(HighlightItem.fromJson(item));
            }
          }
        }

        dev.log(
          'Building HighlightCarouselWidget with ${items.length} items',
          name: 'CityExplorer.Catalog',
        );

        return HighlightCarouselWidget(
          title: data['title']?.toString() ?? 'Highlights',
          items: items,
          onItemTap: (item) {
            dev.log('Highlight item tapped: ${item.title}', name: 'CityExplorer.Interaction');
            context.dispatchEvent(
              UserActionEvent(
                name: 'select_highlight',
                sourceComponentId: context.id,
                context: {'title': item.title, 'category': item.category},
              ),
            );
          },
        );
      },
    ),

    // 3. ItineraryTimelineWidget
    CatalogItem(
      name: 'ItineraryTimelineWidget',
      dataSchema: s.S.object(
        properties: {
          'title': s.S.string(description: 'The title of the itinerary.'),
          'steps': s.S.list(
            items: s.S.object(
              properties: {
                'time': s.S.string(description: 'Activity schedule (e.g., 10:00 AM).'),
                'title': s.S.string(description: 'Activity or destination name.'),
                'description': s.S.string(description: 'Short description of the activity.'),
              },
              required: ['time', 'title', 'description'],
            ),
          ),
        },
        required: ['title', 'steps'],
      ),
      widgetBuilder: (context) {
        final data = context.data as Map<String, dynamic>;
        final rawSteps = data['steps'];
        final List<TimelineStep> steps = [];

        if (rawSteps is List) {
          for (final step in rawSteps) {
            if (step is Map<String, dynamic>) {
              steps.add(TimelineStep.fromJson(step));
            }
          }
        }

        dev.log(
          'Building ItineraryTimelineWidget with ${steps.length} steps',
          name: 'CityExplorer.Catalog',
        );

        return ItineraryTimelineWidget(
          title: data['title']?.toString() ?? 'Your Itinerary', 
          steps: steps,
        );
      },
    ),

    // 4. InteractiveMapPlaceholderWidget
    CatalogItem(
      name: 'InteractiveMapPlaceholderWidget',
      dataSchema: s.S.object(
        properties: {
          'title': s.S.string(description: 'Title of the map.'),
          'pins': s.S.list(
            items: s.S.object(
              properties: {
                'title': s.S.string(description: 'The pin name.'),
                'description': s.S.string(description: 'A short description of the place.'),
                'x': s.S.number(
                  description: 'Relative coordinate X (0.0 to 1.0) on the map canvas.',
                ),
                'y': s.S.number(
                  description: 'Relative coordinate Y (0.0 to 1.0) on the map canvas.',
                ),
              },
              required: ['title', 'description', 'x', 'y'],
            ),
          ),
        },
        required: ['title', 'pins'],
      ),
      widgetBuilder: (context) {
        final data = context.data as Map<String, dynamic>;
        final rawPins = data['pins'];
        final List<MapPin> pins = [];

        if (rawPins is List) {
          for (final pin in rawPins) {
            if (pin is Map<String, dynamic>) {
              pins.add(MapPin.fromJson(pin));
            }
          }
        }

        dev.log(
          'Building InteractiveMapPlaceholderWidget with ${pins.length} pins',
          name: 'CityExplorer.Catalog',
        );

        return InteractiveMapPlaceholderWidget(
          title: data['title']?.toString() ?? 'Map View',
          pins: pins,
          onPinTap: (pin) {
            dev.log('Map pin tapped: ${pin.title}', name: 'CityExplorer.Interaction');
            context.dispatchEvent(
              UserActionEvent(
                name: 'tap_map_pin',
                sourceComponentId: context.id,
                context: {'pin_title': pin.title},
              ),
            );
          },
        );
      },
    ),

    // 5. WeatherForecastWidget
    CatalogItem(
      name: 'WeatherForecastWidget',
      dataSchema: s.S.object(
        properties: {
          'title': s.S.string(description: 'Title of the weather section.'),
          'forecast': s.S.list(
            items: s.S.object(
              properties: {
                'day': s.S.string(),
                'condition': s.S.string(),
                'tempHigh': s.S.string(),
                'tempLow': s.S.string(),
              },
              required: ['day', 'condition', 'tempHigh', 'tempLow'],
            ),
          ),
        },
        required: ['title', 'forecast'],
      ),
      widgetBuilder: (context) {
        final data = context.data as Map<String, dynamic>;
        final rawForecast = data['forecast'];
        final List<ForecastDay> forecast = [];

        if (rawForecast is List) {
          for (final day in rawForecast) {
            if (day is Map<String, dynamic>) {
              forecast.add(ForecastDay.fromJson(day));
            }
          }
        }

        return WeatherForecastWidget(
          title: data['title']?.toString() ?? 'Weather Forecast',
          forecast: forecast,
        );
      },
    ),

    // 6. QuickStatsWidget
    CatalogItem(
      name: 'QuickStatsWidget',
      dataSchema: s.S.object(
        properties: {
          'title': s.S.string(description: 'Title of the stats section.'),
          'stats': s.S.list(
            items: s.S.object(
              properties: {
                'label': s.S.string(),
                'value': s.S.string(),
              },
              required: ['label', 'value'],
            ),
          ),
        },
        required: ['title', 'stats'],
      ),
      widgetBuilder: (context) {
        final data = context.data as Map<String, dynamic>;
        final rawStats = data['stats'];
        final List<QuickStat> stats = [];

        if (rawStats is List) {
          for (final stat in rawStats) {
            if (stat is Map<String, dynamic>) {
              stats.add(QuickStat.fromJson(stat));
            }
          }
        }

        return QuickStatsWidget(
          title: data['title']?.toString() ?? 'Quick Facts',
          stats: stats,
        );
      },
    ),

    // 7. LocalTipsWidget
    CatalogItem(
      name: 'LocalTipsWidget',
      dataSchema: s.S.object(
        properties: {
          'title': s.S.string(description: 'Title of the tips section.'),
          'tips': s.S.list(
            items: s.S.object(
              properties: {
                'category': s.S.string(),
                'tip': s.S.string(),
              },
              required: ['category', 'tip'],
            ),
          ),
        },
        required: ['title', 'tips'],
      ),
      widgetBuilder: (context) {
        final data = context.data as Map<String, dynamic>;
        final rawTips = data['tips'];
        final List<LocalTip> tips = [];

        if (rawTips is List) {
          for (final tip in rawTips) {
            if (tip is Map<String, dynamic>) {
              tips.add(LocalTip.fromJson(tip));
            }
          }
        }

        return LocalTipsWidget(
          title: data['title']?.toString() ?? 'Local Insider Tips',
          tips: tips,
        );
      },
    ),

    // 8. TemplateCustomWidget (Template placeholder for developers to build custom widgets)
    //
    // A CatalogItem represents a bridge between JSON payloads from the LLM and native Flutter Widgets.
    // It has three main elements:
    // - name: The identifier the LLM uses to specify this widget.
    // - dataSchema: The structural JSON schema definition that validates LLM outputs before construction.
    // - widgetBuilder: The function that retrieves the JSON data and builds the corresponding Flutter widget.
    CatalogItem(
      // The identifier that the LLM must match to render this widget.
      name: 'TemplateCustomWidget',
      
      // The schema structure describing all acceptable parameters.
      // This schema is automatically appended to the LLM system prompt via the PromptBuilder.
      dataSchema: s.S.object(
        properties: {
          'title': s.S.string(
            description: 'The title or text to display inside the template widget.',
          ),
        },
        required: ['title'],
      ),
      
      // Extracts properties from the context.data JSON payload and builds the widget.
      widgetBuilder: (context) {
        // Retrieve parameters as a JSON Map.
        final data = context.data as Map<String, dynamic>;
        
        // Safely extract and parse required values.
        final title = data['title']?.toString() ?? 'Template Placeholder';
        
        // Return the native Flutter widget.
        return TemplateCustomWidget(title: title);
      },
    ),
  ];
}
