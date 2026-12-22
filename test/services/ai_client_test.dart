import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stowa/domain/ask_contract.dart';
import 'package:stowa/services/ai_client.dart';

void main() {
  AiClient client(Future<http.Response> Function(http.Request request) handler) =>
      AiClient(http: MockClient(handler), baseUrl: 'https://openrouter.ai/api/v1', apiKey: 'sk-test');

  Future<AiFailure> failureOf(Future<Object?> Function() call) async {
    try {
      await call();
    } on AiFailure catch (failure) {
      return failure;
    }
    fail('ошибки не было');
  }

  http.Response ok(String content) => http.Response(jsonEncode({'choices': [{'message': {'content': content}}]}), 200, headers: {'content-type': 'application/json; charset=utf-8'});

  test('401 и 403 дают auth, 402 — payment', () async {
    for (final (code, kind) in [(401, AiFailureKind.auth), (403, AiFailureKind.auth), (402, AiFailureKind.payment)]) {
      final failure = await failureOf(() => client((_) async => http.Response('{}', code)).chat(model: 'm', messages: const []));
      expect(failure.kind, kind);
    }
  });

  test('429 с retry-after: 30 даёт rateLimit и паузу 30 секунд', () async {
    final failure = await failureOf(() => client((_) async => http.Response('{}', 429, headers: {'retry-after': '30'})).chat(model: 'm', messages: const []));
    expect(failure.kind, AiFailureKind.rateLimit);
    expect(failure.retryAfter, const Duration(seconds: 30));
  });

  test('ответ без choices даёт badResponse', () async {
    final failure = await failureOf(() => client((_) async => http.Response('{"id":"x"}', 200)).chat(model: 'm', messages: const []));
    expect(failure.kind, AiFailureKind.badResponse);
  });

  test('заголовки: Bearer-ключ и X-Title: Stowa, тело с моделью и нулевой температурой', () async {
    late http.Request seen;
    final answer = await client((request) async {
      seen = request;
      return ok('привет');
    }).chat(model: 'nvidia/x:free', messages: const [{'role': 'user', 'content': 'hi'}], responseFormat: const {'type': 'json_object'});
    expect(answer, 'привет');
    expect(seen.url.toString(), 'https://openrouter.ai/api/v1/chat/completions');
    expect(seen.headers['authorization'], 'Bearer sk-test');
    expect(seen.headers['x-title'], 'Stowa');
    final body = jsonDecode(seen.body) as Map<String, Object?>;
    expect(body['model'], 'nvidia/x:free');
    expect(body['temperature'], 0);
    expect(body['response_format'], {'type': 'json_object'});
  });

  test('нет сети даёт network', () async {
    final failure = await failureOf(() => client((_) async => throw const SocketException('нет сети')).chat(model: 'm', messages: const []));
    expect(failure.kind, AiFailureKind.network);
  });

  setUp(forgetPassedVariants);

  AiClient at(String baseUrl, Future<http.Response> Function(http.Request request) handler, {String key = 'k'}) =>
      AiClient(http: MockClient(handler), baseUrl: baseUrl, apiKey: key);

  http.Response json(Object body, [int code = 200]) => http.Response(jsonEncode(body), code, headers: {'content-type': 'application/json; charset=utf-8'});

  group('Anthropic', () {
    const base = 'https://api.anthropic.com/v1';
    const schema = {
      'type': 'object',
      'properties': {
        'title': {'type': ['string', 'null']},
      },
      'required': ['title'],
      'additionalProperties': false,
    };

    test('свой язык: x-api-key, system отдельно, картинка блоком, схема в output_config, без температуры', () async {
      late http.Request seen;
      final answer = await at(base, (request) async {
        seen = request;
        return json({
          'content': [
            {'type': 'thinking', 'thinking': ''},
            {'type': 'text', 'text': '{"title":'},
            {'type': 'text', 'text': '"Чек"}'},
          ],
          'stop_reason': 'end_turn',
        });
      }, key: 'sk-ant-1').chat(
        model: 'claude-opus-5-5',
        messages: const [
          {'role': 'system', 'content': 'Раскладывай'},
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': 'Вещь'},
              {'type': 'image_url', 'image_url': {'url': 'data:image/jpeg;base64,QUJD'}},
            ],
          },
        ],
        responseFormat: const {'type': 'json_schema', 'json_schema': {'name': 's', 'strict': true, 'schema': schema}},
      );
      expect(answer, '{"title":"Чек"}');
      expect(seen.url.toString(), '$base/messages');
      expect(seen.headers['x-api-key'], 'sk-ant-1');
      expect(seen.headers['anthropic-version'], '2023-06-01');
      expect(seen.headers['authorization'], isNull);
      final body = jsonDecode(seen.body) as Map<String, Object?>;
      expect(body['system'], 'Раскладывай');
      expect(body.containsKey('temperature'), isFalse);
      expect(body['max_tokens'], greaterThanOrEqualTo(4096));
      final messages = body['messages'] as List<Object?>;
      expect(messages, hasLength(1));
      expect((messages.single as Map)['content'], [
        {'type': 'text', 'text': 'Вещь'},
        {'type': 'image', 'source': {'type': 'base64', 'media_type': 'image/jpeg', 'data': 'QUJD'}},
      ]);
      final config = body['output_config'] as Map<String, Object?>;
      expect(config['effort'], 'low');
      expect(config['format'], {
        'type': 'json_schema',
        'schema': {
          'type': 'object',
          'properties': {
            'title': {
              'anyOf': [
                {'type': 'string'},
                {'type': 'null'},
              ],
            },
          },
          'required': ['title'],
          'additionalProperties': false,
        },
      });
    });

    test('схема поручения строки уходит без массивов типов: вложенные null — через anyOf', () async {
      late Map<String, Object?> sent;
      await at(base, (request) async {
        sent = jsonDecode(request.body) as Map<String, Object?>;
        return json({
          'content': [
            {'type': 'text', 'text': '{}'},
          ],
          'stop_reason': 'end_turn',
        });
      }).chat(model: 'claude-x', messages: const [{'role': 'user', 'content': 'a'}], responseFormat: askResponseFormat());
      final schema = ((sent['output_config'] as Map)['format'] as Map)['schema'];
      void walk(Object? node) {
        if (node is Map) {
          expect(node['type'], isNot(isA<List<Object?>>()));
          node.values.forEach(walk);
        } else if (node is List) {
          node.forEach(walk);
        }
      }

      walk(schema);
      expect(jsonEncode(schema), contains('anyOf'));
    });

    test('модель не знает силы размышлений — повтор без неё, дальше сразу без неё', () async {
      final bodies = <Map<String, Object?>>[];
      final client = at(base, (request) async {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        bodies.add(body);
        if ((body['output_config'] as Map?)?['effort'] != null) return json({'type': 'error', 'error': {'type': 'invalid_request_error', 'message': 'effort: not supported'}}, 400);
        return json({'content': [{'type': 'text', 'text': 'ok'}], 'stop_reason': 'end_turn'});
      });
      const messages = [{'role': 'user', 'content': 'hi'}];
      expect(await client.chat(model: 'claude-haiku-4-5', messages: messages), 'ok');
      expect(await client.chat(model: 'claude-haiku-4-5', messages: messages), 'ok');
      expect(bodies, hasLength(3));
    });

    test('кончились кредиты — payment, отказ модели — badResponse', () async {
      final money = await failureOf(() => at(base, (_) async => json({'type': 'error', 'error': {'type': 'invalid_request_error', 'message': 'Your credit balance is too low to access the Anthropic API.'}}, 400)).chat(model: 'm', messages: const []));
      expect(money.kind, AiFailureKind.payment);
      final refusal = await failureOf(() => at(base, (_) async => json({'content': [], 'stop_reason': 'refusal'})).chat(model: 'm', messages: const []));
      expect(refusal.kind, AiFailureKind.badResponse);
    });

    test('ключ проверяется списком моделей, список — постранично, все видят картинки', () async {
      final asked = <String>[];
      final client = at(base, (request) async {
        asked.add(request.url.query);
        if (request.url.queryParameters['after_id'] == null && request.url.queryParameters['limit'] == '1000') {
          return json({'data': [{'id': 'claude-opus-5-5', 'display_name': 'Claude Opus 5.5'}], 'has_more': true, 'last_id': 'claude-opus-5-5'});
        }
        return json({'data': [{'id': 'claude-fable-5-2', 'display_name': 'Claude Fable 5.2'}], 'has_more': false});
      });
      await client.check();
      expect(asked.single, 'limit=1');
      final models = await client.models();
      expect([for (final model in models) model.id], ['claude-opus-5-5', 'claude-fable-5-2']);
      expect(models.every((model) => model.seesImages), isTrue);
    });
  });

  group('языком OpenAI', () {
    test('Google и xAI отвечают на чужой ключ 400 — это auth', () async {
      for (final (base, body) in [
        ('https://generativelanguage.googleapis.com/v1beta/openai', {'error': {'code': 400, 'message': 'Please pass a valid API key', 'status': 'INVALID_ARGUMENT'}}),
        ('https://api.x.ai/v1', {'code': 'invalid-argument', 'error': 'Incorrect API key provided.'}),
      ]) {
        final failure = await failureOf(() => at(base, (_) async => json(body, 400)).check());
        expect(failure.kind, AiFailureKind.auth, reason: base);
      }
    });

    test('429 insufficient_quota — деньги, а не «подождать»', () async {
      final failure = await failureOf(() => at('https://api.openai.com/v1', (_) async => json({'error': {'code': 'insufficient_quota'}}, 429)).chat(model: 'm', messages: const []));
      expect(failure.kind, AiFailureKind.payment);
    });

    test('модель не берёт температуру 0 и строгую схему — упрощается, пока не ответит', () async {
      final bodies = <Map<String, Object?>>[];
      final answer = await at('https://api.openai.com/v1', (request) async {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        bodies.add(body);
        if (body.containsKey('temperature')) return json({'error': {'message': "Unsupported value: 'temperature'"}}, 400);
        if ((body['response_format'] as Map?)?['type'] == 'json_schema') return json({'error': {'message': 'response_format json_schema unsupported'}}, 400);
        return ok('{}');
      }).chat(model: 'gpt-x', messages: const [{'role': 'user', 'content': 'hi'}], responseFormat: const {'type': 'json_schema', 'json_schema': {'name': 's', 'schema': {}}});
      expect(answer, '{}');
      expect(bodies, hasLength(3));
      expect(bodies.last['response_format'], {'type': 'json_object'});
    });

    test('откат схемы помнится отдельно для каждой: отказ разбора не упрощает поручение строки', () async {
      final formats = <Object?>[];
      final strict = <String>{};
      Future<http.Response> handler(http.Request request) async {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        final format = body['response_format'] as Map?;
        formats.add(format?['type']);
        // модель не берёт строгую схему разбора, а схему поручения берёт
        final name = (format?['json_schema'] as Map?)?['name'];
        if (format?['type'] == 'json_schema' && name == 'stowa_sort') return json({'error': {'message': 'schema unsupported'}}, 400);
        if (format?['type'] == 'json_schema') strict.add(name as String);
        return ok('{}');
      }

      final ai = at('https://api.openai.com/v1', handler);
      const sort = {'type': 'json_schema', 'json_schema': {'name': 'stowa_sort', 'schema': <String, Object?>{}}};
      const ask = {'type': 'json_schema', 'json_schema': {'name': 'stowa_ask', 'schema': <String, Object?>{}}};
      await ai.chat(model: 'gpt-x', messages: const [{'role': 'user', 'content': 'a'}], responseFormat: sort);
      formats.clear();
      await ai.chat(model: 'gpt-x', messages: const [{'role': 'user', 'content': 'b'}], responseFormat: ask);
      expect(formats.first, 'json_schema');
      expect(strict, {'stowa_ask'});
    });

    test('знакомый поставщик проверяет ключ сразу списком моделей, Gemini отдаёт имена без models/', () async {
      final asked = <String>[];
      final client = at('https://generativelanguage.googleapis.com/v1beta/openai', (request) async {
        asked.add(request.url.path);
        return json({'data': [{'id': 'models/gemini-2.5-flash', 'object': 'model'}]});
      });
      await client.check();
      expect(asked.single, '/v1beta/openai/models');
      expect((await client.models()).single.id, 'gemini-2.5-flash');
    });

    test('где список моделей открыт, ключ проверяет запрос в одно слово', () async {
      late http.Request seen;
      await at('https://router.huggingface.co/v1', (request) async {
        seen = request;
        return ok('o');
      }).check();
      expect(seen.url.path, '/v1/chat/completions');
      expect((jsonDecode(seen.body) as Map)['max_tokens'], 1);
      final failure = await failureOf(() => at('https://router.huggingface.co/v1', (_) async => json({}, 401)).check());
      expect(failure.kind, AiFailureKind.auth);
    });
  });

  // хозяин 22.12.2026: дневник питания на 13 страниц — ответ идёт дольше полутора минут, и
  // обычный запрос обрывался бы по сроку
  group('длинный ответ потоком', () {
    /// Поток событий: каждое — своим куском через [pause].
    AiClient streaming(String baseUrl, List<String> events, {Duration pause = Duration.zero, void Function(Map<String, Object?> body)? onBody}) => AiClient(
      http: MockClient.streaming((request, bytes) async {
        onBody?.call(jsonDecode(await bytes.bytesToString()) as Map<String, Object?>);
        final parts = StreamController<List<int>>();
        for (final (index, event) in events.indexed) {
          Timer(pause * (index + 1), () {
            parts.add(utf8.encode(event));
            if (index == events.length - 1) parts.close();
          });
        }
        return http.StreamedResponse(parts.stream, 200, headers: {'content-type': 'text/event-stream'});
      }),
      baseUrl: baseUrl,
      apiKey: 'k',
    );
    const claude = 'https://api.anthropic.com/v1', router = 'https://openrouter.ai/api/v1';
    String event(Object json) => 'data: ${jsonEncode(json)}\n\n';
    String claudeText(String text) => 'event: content_block_delta\n${event({'type': 'content_block_delta', 'delta': {'type': 'text_delta', 'text': text}})}';
    String claudeEnd(String stop) => event({'type': 'message_delta', 'delta': {'stop_reason': stop}});
    String routerText(String? text, [String? finish]) => event({'choices': [{'delta': {'content': text}, 'finish_reason': finish}]});

    test('Anthropic: текст собирается из кусков, просится поток и запас ответа больше', () async {
      late Map<String, Object?> sent;
      final answer = await streaming(claude, [
        event({'type': 'message_start', 'message': <String, Object?>{}}),
        event({'type': 'content_block_delta', 'delta': {'type': 'thinking_delta', 'thinking': 'думаю'}}),
        claudeText('{"за'),
        'event: ping\ndata: {"type": "ping"}\n\n',
        claudeText('втрак"}'),
        claudeEnd('end_turn'),
      ], onBody: (body) => sent = body).chat(model: 'm', messages: const [], long: true);
      expect(answer, '{"завтрак"}');
      expect((sent['stream'], sent['max_tokens']), (true, 32000));
    });

    test('язык OpenAI: куски, пустые события и [DONE]', () async {
      final answer = await streaming(router, [': OPENROUTER PROCESSING\n\n', routerText(''), routerText('при'), routerText('вет'), routerText(null, 'stop'), 'data: [DONE]\n\n']).chat(model: 'm', messages: const [], long: true);
      expect(answer, 'привет');
    });

    test('буква, разрезанная между кусками, цела', () async {
      final bytes = utf8.encode(routerText('ёж', 'stop'));
      final cut = bytes.indexOf(utf8.encode('ё').first) + 1;
      final client = AiClient(
        http: MockClient.streaming((_, _) async => http.StreamedResponse(Stream.fromIterable([bytes.sublist(0, cut), bytes.sublist(cut)]), 200)),
        baseUrl: router,
        apiKey: 'k',
      );
      expect(await client.chat(model: 'm', messages: const [], long: true), 'ёж');
    });

    test('поставщик поток не понял и ответил целиком — тоже ответ', () async {
      expect(await client((_) async => ok('привет')).chat(model: 'm', messages: const [], long: true), 'привет');
    });

    // время настоящее: в поддельном Stream.timeout не замечает конца потока
    test('идёт долго, но идёт — срок не вышел; замолчал — вышел', () async {
      final before = aiQuiet;
      aiQuiet = const Duration(seconds: 1);
      addTearDown(() => aiQuiet = before);
      final parts = [for (var part = 0; part < 6; part++) routerText('$part'), routerText(null, 'stop')];
      expect(await streaming(router, parts, pause: const Duration(milliseconds: 250)).chat(model: 'm', messages: const [], long: true), '012345');
      final failure = await failureOf(() => streaming(router, [routerText('a'), routerText('b')], pause: const Duration(seconds: 3)).chat(model: 'm', messages: const [], long: true));
      expect(failure.kind, AiFailureKind.timeout);
    });

    test('ответ не уместился — сказано об этом, а не обрывок', () async {
      for (final call in [
        () => streaming(claude, [claudeText('{"no'), claudeEnd('max_tokens')]).chat(model: 'm', messages: const [], long: true),
        () => streaming(router, [routerText('{"no', 'length')]).chat(model: 'm', messages: const [], long: true),
        () => at(claude, (_) async => json({'content': [{'type': 'text', 'text': '{"no'}], 'stop_reason': 'max_tokens'})).chat(model: 'm', messages: const []),
      ]) {
        final failure = await failureOf(call);
        expect((failure.kind, failure.cut), (AiFailureKind.badResponse, true));
      }
    });

    test('сбой посреди потока — сбой поставщика; поток оборвался без конца — сеть', () async {
      for (final (baseUrl, events) in [
        (claude, [claudeText('{'), event({'type': 'error', 'error': {'type': 'overloaded_error', 'message': 'Overloaded'}})]),
        (router, [routerText('{'), event({'error': {'message': 'Provider returned error'}})]),
      ]) {
        expect((await failureOf(() => streaming(baseUrl, events).chat(model: 'm', messages: const [], long: true))).kind, AiFailureKind.server);
      }
      expect((await failureOf(() => streaming(claude, [claudeText('{"no')]).chat(model: 'm', messages: const [], long: true))).kind, AiFailureKind.network);
    });
  });

  test('500 — server, проверка ключа ходит в /models', () async {
    final failure = await failureOf(() => client((_) async => http.Response('oops', 503)).chat(model: 'm', messages: const []));
    expect(failure.kind, AiFailureKind.server);
    late Uri asked;
    await client((request) async {
      asked = request.url;
      return http.Response('{"data":[]}', 200);
    }).check();
    expect(asked.path, '/api/v1/key');
  });
}
