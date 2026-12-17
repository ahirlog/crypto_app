import 'dart:convert';
import 'dart:io';

/// Loads a JSON fixture captured from the real APIs.
Object? fixture(String name) => jsonDecode(File('test/fixtures/$name').readAsStringSync());

String fixtureRaw(String name) => File('test/fixtures/$name').readAsStringSync();
