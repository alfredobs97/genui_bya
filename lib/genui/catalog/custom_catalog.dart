import 'dart:developer' as dev;
import 'package:genui/genui.dart';
import 'package:json_schema_builder/json_schema_builder.dart' as s;
import 'widgets/city_hero_widget.dart';
import 'widgets/highlight_carousel_widget.dart';
import 'widgets/itinerary_timeline_widget.dart';
import 'widgets/interactive_map_placeholder_widget.dart';

/// Catalog of custom components created for the City Explorer workshop.
class CityExplorerCatalog {
  static const String catalogId = 'cityExplorerCatalogId';
  static const String customCatalogId = 'cityExplorerCustomCatalogId';

  static Catalog get customCatalog => Catalog([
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
        final cityName = data['cityName'] ?? '';
        dev.log('Building CityHeroWidget for: $cityName', name: 'CityExplorer.Catalog');
        return CityHeroWidget(
          cityName: cityName,
          description: data['description'] ?? '',
          temperature: data['temperature'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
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
        final rawItems = List<Map<String, dynamic>>.from(data['items'] ?? []);
        final items = rawItems.map((e) => HighlightItem.fromJson(e)).toList();

        dev.log(
          'Building HighlightCarouselWidget with ${items.length} items',
          name: 'CityExplorer.Catalog',
        );

        return HighlightCarouselWidget(
          title: data['title'] ?? 'Highlights',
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
        final rawSteps = List<Map<String, dynamic>>.from(data['steps'] ?? []);
        final steps = rawSteps.map((e) => TimelineStep.fromJson(e)).toList();

        dev.log(
          'Building ItineraryTimelineWidget with ${steps.length} steps',
          name: 'CityExplorer.Catalog',
        );

        return ItineraryTimelineWidget(title: data['title'] ?? 'Your Itinerary', steps: steps);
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
        final rawPins = List<Map<String, dynamic>>.from(data['pins'] ?? []);
        final pins = rawPins.map((e) => MapPin.fromJson(e)).toList();

        dev.log(
          'Building InteractiveMapPlaceholderWidget with ${pins.length} pins',
          name: 'CityExplorer.Catalog',
        );

        return InteractiveMapPlaceholderWidget(
          title: data['title'] ?? 'Map View',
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
  ], catalogId: customCatalogId);

  static Catalog get basicCatalogWithCustom => BasicCatalogItems.asCatalog().copyWith(
    catalogId: catalogId,
    newItems: [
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
          final cityName = data['cityName'] ?? '';
          dev.log('Building CityHeroWidget for: $cityName', name: 'CityExplorer.Catalog');
          return CityHeroWidget(
            cityName: cityName,
            description: data['description'] ?? '',
            temperature: data['temperature'] ?? '',
            imageUrl: data['imageUrl'] ?? '',
          );
        },
      ),

      // 3. HighlightCarouselWidget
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
          final rawItems = List<Map<String, dynamic>>.from(data['items'] ?? []);
          final items = rawItems.map((e) => HighlightItem.fromJson(e)).toList();

          dev.log(
            'Building HighlightCarouselWidget with ${items.length} items',
            name: 'CityExplorer.Catalog',
          );

          return HighlightCarouselWidget(
            title: data['title'] ?? 'Highlights',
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
          final rawSteps = List<Map<String, dynamic>>.from(data['steps'] ?? []);
          final steps = rawSteps.map((e) => TimelineStep.fromJson(e)).toList();

          dev.log(
            'Building ItineraryTimelineWidget with ${steps.length} steps',
            name: 'CityExplorer.Catalog',
          );

          return ItineraryTimelineWidget(title: data['title'] ?? 'Your Itinerary', steps: steps);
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
          final rawPins = List<Map<String, dynamic>>.from(data['pins'] ?? []);
          final pins = rawPins.map((e) => MapPin.fromJson(e)).toList();

          dev.log(
            'Building InteractiveMapPlaceholderWidget with ${pins.length} pins',
            name: 'CityExplorer.Catalog',
          );

          return InteractiveMapPlaceholderWidget(
            title: data['title'] ?? 'Map View',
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
    ],
  );
}
