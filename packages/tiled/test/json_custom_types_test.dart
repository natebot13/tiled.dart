import 'dart:convert';

import 'package:test/test.dart';
import 'package:tiled/tiled.dart';

class _JsonTileset extends TsxProvider {
  @override
  String get filename => 'external.tsj';

  @override
  Parser getSource(String key) => JsonParser({
    'name': 'external',
    'tilewidth': 16,
    'tileheight': 16,
    'tilecount': 2,
    'columns': 2,
    'image': 'external.png',
    'imagewidth': 32,
    'imageheight': 16,
    'objectalignment': 'bottomleft',
  });

  @override
  Parser? getCachedSource() => null;
}

void main() {
  group('JSON maps', () {
    late TiledMap map;

    setUp(() {
      map = TileMapParser.parseJson(
        jsonEncode({
          'width': 1,
          'height': 1,
          'tilewidth': 16,
          'tileheight': 16,
          'tilesets': [
            {'firstgid': 1, 'source': 'external.tsj'},
            {
              'firstgid': 3,
              'name': 'collection',
              'tilecount': 1,
              'tiles': [
                {
                  'id': 0,
                  'image': 'single.png',
                  'imagewidth': 8,
                  'imageheight': 9,
                },
              ],
            },
          ],
          'layers': [
            {
              'type': 'imagelayer',
              'name': 'bg',
              'image': 'bg.png',
              'tintcolor': '#ff0000',
            },
            {
              'type': 'objectgroup',
              'name': 'objects',
              'objects': [
                {
                  'id': 1,
                  'x': 1,
                  'y': 2,
                  'properties': [
                    {
                      'name': 'health',
                      'type': 'class',
                      'propertytype': 'Health',
                      'value': {'max': 5},
                    },
                    {
                      'name': 'side',
                      'type': 'string',
                      'propertytype': 'Side',
                      'value': 'left',
                    },
                  ],
                },
              ],
            },
          ],
        }),
        tsxList: [_JsonTileset()],
      );
    });

    test('loads external tilesets', () {
      final tileset = map.tilesets.first;
      expect(tileset.name, 'external');
      expect(tileset.image?.source, 'external.png');
      expect(tileset.image?.width, 32);
      expect(tileset.objectAlignment, ObjectAlignment.bottomLeft);
    });

    test('loads image collection tilesets', () {
      final tileset = map.tilesets.last;
      expect(tileset.image, isNull);
      expect(tileset.tiles.single.image?.source, 'single.png');
      expect(tileset.tiles.single.image?.height, 9);
    });

    test('loads image layers', () {
      final layer = map.layers.first as ImageLayer;
      expect(layer.image.source, 'bg.png');
      expect(layer.tintColor, const ColorData.rgb(255, 0, 0));
    });

    test('loads custom class and enum properties', () {
      final object = (map.layers.last as ObjectGroup).objects.single;
      final health = object.properties.getProperty<CustomTypeProperty>(
        'health',
      )!;
      expect(health.propertyType, 'Health');
      expect(health.value, {'max': 5});
      final side = object.properties.getProperty<StringProperty>('side')!;
      expect(side.propertyType, 'Side');
      expect(side.value, 'left');
    });
  });
}
