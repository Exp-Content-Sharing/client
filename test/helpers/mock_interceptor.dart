import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';

InterceptorsWrapper getMockInterceptor() {
  return InterceptorsWrapper(
    onRequest: (options, handler) {
      if (options.path.contains('/api/auth/account/register')) {
        handler.resolve(Response(
          requestOptions: options,
          data: {'message': 'User registered successfully'},
          statusCode: 201,
        ));
      } else if (options.path.contains('/api/auth/account/login')) {
        final file = File('test/fixtures/login.json');
        final content = file.readAsStringSync();
        final data = json.decode(content);
        handler.resolve(Response(
          requestOptions: options,
          data: data,
          statusCode: 200,
        ));
      } else if (options.path.contains('/api/content/content/count')) {
        final file = File('test/fixtures/content_count.json');
        final content = file.readAsStringSync();
        final data = json.decode(content);
        handler.resolve(Response(
          requestOptions: options,
          data: data,
          statusCode: 200,
        ));
      } else if (RegExp(r'/api/content/content/\d+').hasMatch(options.path)) {
        final id = int.parse(options.path.split('/').last);
        final file = File('test/fixtures/content_list.json');
        final content = file.readAsStringSync();
        final List<dynamic> list = json.decode(content);
        final item =
            list.firstWhere((i) => i['id'] == id, orElse: () => list.first);
        handler.resolve(Response(
          requestOptions: options,
          data: item,
          statusCode: 200,
        ));
      } else if (options.path.contains('/api/content/content')) {
        final file = File('test/fixtures/content_list.json');
        final content = file.readAsStringSync();
        final data = json.decode(content);
        handler.resolve(Response(
          requestOptions: options,
          data: data,
          statusCode: 200,
        ));
      } else {
        handler.next(options);
      }
    },
  );
}
