import 'dart:async';
import 'dart:convert';

/// حدث واحد مكتمل من بث Server-Sent Events.
class ServerEvent {
  const ServerEvent(this.name, this.data);

  final String name;
  final String data;
}

/// يحوّل بايتات `text/event-stream` إلى أحداث. التعليقات (نبضات `: ping`)
/// تُتجاهل، وحدث موزّع على دفعتي شبكة يُجمع أولاً.
Stream<ServerEvent> parseEventStream(Stream<List<int>> bytes) async* {
  final decoded = utf8.decoder.bind(bytes);
  var buffer = '';

  await for (final chunk in decoded) {
    buffer += chunk.replaceAll('\r\n', '\n');
    var end = buffer.indexOf('\n\n');
    while (end >= 0) {
      final event = _parseFrame(buffer.substring(0, end));
      buffer = buffer.substring(end + 2);
      if (event != null) yield event;
      end = buffer.indexOf('\n\n');
    }
  }
}

ServerEvent? _parseFrame(String frame) {
  var name = 'message';
  final data = <String>[];
  for (final line in frame.split('\n')) {
    if (line.startsWith('event:')) {
      name = line.substring(6).trim();
    } else if (line.startsWith('data:')) {
      data.add(line.substring(5).trimLeft());
    }
  }
  return data.isEmpty ? null : ServerEvent(name, data.join('\n'));
}
