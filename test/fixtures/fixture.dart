import 'dart:convert';
import 'dart:io';

/// Reads `test/fixtures/<name>` as a JSON object.
///
/// Every call decodes the file again, so a test can mutate the result freely.
Map<String, dynamic> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync())
        as Map<String, dynamic>;
