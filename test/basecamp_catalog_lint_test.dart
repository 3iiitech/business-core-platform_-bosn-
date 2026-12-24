import 'package:business_core_platform_bosn/business_core_platform_bosn.dart';
import 'package:test/test.dart';

void main() {
  group('lintBasecampCatalogJson', () {
    test('accepts a minimal valid catalog', () {
      const json = '''
{
  "source": "https://example.com/integrations.yml",
  "categories": [
    {"category": 1, "title": "Apps", "slug": "apps"}
  ],
  "integrations": [
    {
      "title": "Example",
      "description": "Example integration",
      "url": "https://example.com/integration",
      "image": "extras/example.png",
      "category": 1
    }
  ]
}
''';

      final result = lintBasecampCatalogJson(json);

      expect(result.isValid, isTrue);
      expect(result.issues, isEmpty);
    });

    test('reports invalid JSON', () {
      final result = lintBasecampCatalogJson('{');

      expect(result.isValid, isFalse);
      expect(result.issues.single.code, 'invalid_json');
    });

    test('reports unknown category references', () {
      final result = lintBasecampCatalog({
        'source': 'https://example.com/integrations.yml',
        'categories': [
          {'category': 1, 'title': 'Apps', 'slug': 'apps'},
        ],
        'integrations': [
          {
            'title': 'Example',
            'description': 'Example integration',
            'url': 'https://example.com/integration',
            'image': 'extras/example.png',
            'category': 2,
          },
        ],
      });

      expect(
        result.issues.map((issue) => issue.code),
        contains('unknown_category'),
      );
    });

    test('reports duplicate integration URLs', () {
      final result = lintBasecampCatalog({
        'source': 'https://example.com/integrations.yml',
        'categories': [
          {'category': 1, 'title': 'Apps', 'slug': 'apps'},
        ],
        'integrations': [
          {
            'title': 'First',
            'description': 'First integration',
            'url': 'https://example.com/integration',
            'image': 'extras/first.png',
            'category': 1,
          },
          {
            'title': 'Second',
            'description': 'Second integration',
            'url': 'https://example.com/integration',
            'image': 'extras/second.png',
            'category': 1,
          },
        ],
      });

      expect(
        result.issues.map((issue) => issue.code),
        contains('duplicate_integration_url'),
      );
    });
  });
}
