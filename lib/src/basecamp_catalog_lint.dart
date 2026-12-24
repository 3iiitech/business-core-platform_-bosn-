import 'dart:convert';

/// A single problem found while linting a Basecamp integration catalog.
class BasecampCatalogLintIssue {
  const BasecampCatalogLintIssue({
    required this.code,
    required this.path,
    required this.message,
  });

  final String code;
  final String path;
  final String message;
}

/// The result of linting a Basecamp integration catalog.
class BasecampCatalogLintResult {
  BasecampCatalogLintResult(this.issues)
      : issues = List.unmodifiable(issues);

  final List<BasecampCatalogLintIssue> issues;

  bool get isValid => issues.isEmpty;
}

/// Parses [json] and reports structural and referential problems.
BasecampCatalogLintResult lintBasecampCatalogJson(String json) {
  try {
    return lintBasecampCatalog(jsonDecode(json));
  } on FormatException catch (error) {
    return BasecampCatalogLintResult([
      BasecampCatalogLintIssue(
        code: 'invalid_json',
        path: r'$',
        message: error.message,
      ),
    ]);
  }
}

/// Lints a decoded Basecamp integration catalog.
BasecampCatalogLintResult lintBasecampCatalog(Object? decoded) {
  final issues = <BasecampCatalogLintIssue>[];

  if (decoded is! Map) {
    issues.add(const BasecampCatalogLintIssue(
      code: 'invalid_root',
      path: r'$',
      message: 'Catalog must be a JSON object.',
    ));
    return BasecampCatalogLintResult(issues);
  }

  final catalog = decoded;
  _lintRequiredUrl(
    catalog['source'],
    r'$.source',
    'missing_source',
    'source',
    issues,
  );

  final categoryIds = <int>{};
  final categorySlugs = <String>{};
  final categoryList = catalog['categories'];

  if (categoryList is! List) {
    issues.add(const BasecampCatalogLintIssue(
      code: 'invalid_categories',
      path: r'$.categories',
      message: 'categories must be a JSON array.',
    ));
  } else {
    for (var index = 0; index < categoryList.length; index++) {
      final path = r'$.categories[' + '$index]';
      final category = categoryList[index];
      if (category is! Map) {
        issues.add(BasecampCatalogLintIssue(
          code: 'invalid_category',
          path: path,
          message: 'Category must be a JSON object.',
        ));
        continue;
      }

      final id = category['category'];
      if (id is int && id > 0) {
        if (!categoryIds.add(id)) {
          issues.add(BasecampCatalogLintIssue(
            code: 'duplicate_category',
            path: '$path.category',
            message: 'Duplicate category ID: $id.',
          ));
        }
      } else {
        issues.add(BasecampCatalogLintIssue(
          code: 'invalid_category_id',
          path: '$path.category',
          message: 'category must be a positive integer.',
        ));
      }

      _lintRequiredString(
        category['title'],
        '$path.title',
        'missing_category_title',
        'title',
        issues,
      );

      final slug = category['slug'];
      if (slug is String && slug.trim().isNotEmpty) {
        if (!categorySlugs.add(slug)) {
          issues.add(BasecampCatalogLintIssue(
            code: 'duplicate_category_slug',
            path: '$path.slug',
            message: 'Duplicate category slug: $slug.',
          ));
        }
      } else {
        issues.add(BasecampCatalogLintIssue(
          code: 'missing_category_slug',
          path: '$path.slug',
          message: 'slug must be a non-empty string.',
        ));
      }
    }
  }

  final integrationList = catalog['integrations'];
  if (integrationList is! List) {
    issues.add(const BasecampCatalogLintIssue(
      code: 'invalid_integrations',
      path: r'$.integrations',
      message: 'integrations must be a JSON array.',
    ));
  } else {
    final integrationUrls = <String>{};

    for (var index = 0; index < integrationList.length; index++) {
      final path = r'$.integrations[' + '$index]';
      final integration = integrationList[index];
      if (integration is! Map) {
        issues.add(BasecampCatalogLintIssue(
          code: 'invalid_integration',
          path: path,
          message: 'Integration must be a JSON object.',
        ));
        continue;
      }

      _lintRequiredString(
        integration['title'],
        '$path.title',
        'missing_integration_title',
        'title',
        issues,
      );
      _lintRequiredString(
        integration['description'],
        '$path.description',
        'missing_integration_description',
        'description',
        issues,
      );
      _lintRequiredString(
        integration['image'],
        '$path.image',
        'missing_integration_image',
        'image',
        issues,
      );

      final url = integration['url'];
      if (url is String && _isHttpUrl(url)) {
        if (!integrationUrls.add(url)) {
          issues.add(BasecampCatalogLintIssue(
            code: 'duplicate_integration_url',
            path: '$path.url',
            message: 'Duplicate integration URL: $url.',
          ));
        }
      } else {
        issues.add(BasecampCatalogLintIssue(
          code: 'invalid_integration_url',
          path: '$path.url',
          message: 'url must be a valid HTTP(S) URL.',
        ));
      }

      final category = integration['category'];
      if (category is int) {
        if (!categoryIds.contains(category)) {
          issues.add(BasecampCatalogLintIssue(
            code: 'unknown_category',
            path: '$path.category',
            message: 'Unknown category ID: $category.',
          ));
        }
      } else {
        issues.add(BasecampCatalogLintIssue(
          code: 'invalid_integration_category',
          path: '$path.category',
          message: 'category must be an integer.',
        ));
      }
    }
  }

  return BasecampCatalogLintResult(issues);
}

void _lintRequiredString(
  Object? value,
  String path,
  String code,
  String field,
  List<BasecampCatalogLintIssue> issues,
) {
  if (value is! String || value.trim().isEmpty) {
    issues.add(BasecampCatalogLintIssue(
      code: code,
      path: path,
      message: '$field must be a non-empty string.',
    ));
  }
}

void _lintRequiredUrl(
  Object? value,
  String path,
  String code,
  String field,
  List<BasecampCatalogLintIssue> issues,
) {
  if (value is! String || !_isHttpUrl(value)) {
    issues.add(BasecampCatalogLintIssue(
      code: code,
      path: path,
      message: '$field must be a valid HTTP(S) URL.',
    ));
  }
}

bool _isHttpUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}
