import 'dart:convert';

import 'package:http/http.dart' as http;

import '../failures.dart';

// Parte común de todas las peticiones: GET, comprobación del código de respuesta, análisis del objeto JSON.
// Todos los errores se convierten en WeatherFailure, para que el resto del código no sepa de
// SocketException, ClientException y demás «fontanería».
Future<Map<String, dynamic>> getJson(
  http.Client client,
  Uri uri, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final http.Response response;
  try {
    response = await client.get(uri).timeout(timeout);
  } on Exception {
    // Aquí cae todo lo que pasa «en el cable»: sin red (ClientException,
    // incluso con SocketException dentro), corte, TLS, tiempo de espera (TimeoutException).
    // dart:io no se importa aquí: en la web no existe.
    throw const ConnectionFailure();
  }

  if (response.statusCode != 200) {
    throw ServerFailure(statusCode: response.statusCode);
  }

  try {
    // Decodificamos los BYTES como UTF-8 nosotros. response.body adivina la codificación por la
    // cabecera, y sin `charset=utf-8` «Île-de-France» se convierte en caracteres rotos.
    final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
  } on FormatException {
    // no es JSON: fallamos más abajo
  }
  throw const ServerFailure();
}

// Envoltorio para analizar datos AJENOS: cualquier sorpresa en su forma
// (falta una clave, tipo distinto, número en vez de texto) significa «el servidor respondió algo raro».
// Capturamos justo Object: TypeError y RangeError son Error, no Exception.
T parseResponse<T>(T Function() parse) {
  try {
    return parse();
  } on Object {
    throw const ServerFailure();
  }
}
