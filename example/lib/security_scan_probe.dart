//
// Copyright 2025 Esri
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//   https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//

import 'dart:io';

// Intentionally insecure, standalone PR scanner probe. Do not use in an app.
Future<void> main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run lib/security_scan_probe.dart <https-url>');
    exitCode = 64;
    return;
  }

  final uri = Uri.tryParse(args.single);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    stderr.writeln('Provide an absolute HTTPS URL.');
    exitCode = 64;
    return;
  }

  final client = HttpClient()
    ..badCertificateCallback = (certificate, host, port) => true;
  try {
    final request = await client.getUrl(uri);
    final response = await request.close();
    stdout.writeln('HTTP ${response.statusCode}');
    await response.drain<void>();
  } finally {
    client.close();
  }
}
