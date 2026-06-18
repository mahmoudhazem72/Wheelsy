// import 'dart:async';
// import 'dart:isolate';
// import 'package:final_model_detection/model_helper_files/map_to_detection.dart';
// import 'package:final_model_detection/model_helper_files/yolo_detection.dart';
// import 'package:final_model_detection/model_helper_files/yolo_detection_manager.dart';
// import 'package:final_model_detection/yolo_detection_manager.dart';
// import 'package:flutter/foundation.dart';

// class YoloIsolateWorker {
//   final double confThreshold;
//   final double nmsThreshold;

//   YoloIsolateWorker({required this.confThreshold, required this.nmsThreshold});

//   Isolate? _isolate;
//   SendPort? _sendPort;
//   ReceivePort? _receivePort;
//   final Map<int, Completer<List<YoloDetection>>> _pending = {};
//   int _nextId = 0;

//   bool get ready => _sendPort != null;

//   Future<void> start(Uint8List modelBytes) async {
//     _receivePort = ReceivePort();
//     final initCompleter = Completer<SendPort>();

//     // ✅ FIX: listener واحد يُعالج كل الرسائل دون race condition
//     _receivePort!.listen((msg) {
//       if (!initCompleter.isCompleted) {
//         if (msg is SendPort) {
//           initCompleter.complete(msg);
//         } else if (msg is Map && msg['error'] != null) {
//           initCompleter.completeError(StateError(msg['error'] as String));
//         }
//         return; // init messages handled separately
//       }
//       _onMessage(msg);
//     });

//     _isolate = await Isolate.spawn(
//       isolateMain,
//       IsolateArgs(
//         sendPort: _receivePort!.sendPort,
//         modelBytes: TransferableTypedData.fromList([modelBytes]),
//         confThreshold: confThreshold,
//         nmsThreshold: nmsThreshold,
//       ),
//       debugName: 'YoloDetectionIsolate',
//     );

//     _sendPort = await initCompleter.future;
//   }

//   Future<List<YoloDetection>> detect({
//     required List<PlaneData> planes,
//     required int width,
//     required int height,
//     required bool frontCamera,
//     required bool rotateForAndroid,
//   }) {
//     final int id = _nextId++;
//     final completer = Completer<List<YoloDetection>>();
//     _pending[id] = completer;

//     // نُحوّل bytes إلى TransferableTypedData لتجنب النسخ
//     _sendPort!.send({
//       'id': id,
//       'yBytes': TransferableTypedData.fromList([planes[0].bytes]),
//       'uBytes': TransferableTypedData.fromList([planes[1].bytes]),
//       'vBytes': TransferableTypedData.fromList([planes[2].bytes]),
//       'yRowStride': planes[0].bytesPerRow,
//       'uvRowStride': planes[1].bytesPerRow,
//       'uvPixelStride': planes[1].bytesPerPixel,
//       'width': width,
//       'height': height,
//       'frontCamera': frontCamera,
//       'rotateForAndroid': rotateForAndroid,
//     });

//     return completer.future;
//   }

//   Future<void> stop() async {
//     _sendPort?.send({'id': -1});
//     await Future.delayed(const Duration(milliseconds: 200));
//     _isolate?.kill(priority: Isolate.immediate);
//     _receivePort?.close();
//     _isolate = null;
//     _receivePort = null;
//     _sendPort = null;
//   }

//   void _onMessage(dynamic msg) {
//     if (msg is! Map) return;
//     final int? id = msg['id'] as int?;
//     if (id == null) return;
//     final completer = _pending.remove(id);
//     if (completer == null) return;

//     if (msg['error'] != null) {
//       debugPrint('[YoloIsolate] Error id=$id: ${msg['error']}');
//       completer.complete([]);
//     } else {
//       final raw = msg['result'] as List<dynamic>;
//       completer.complete(
//         raw.map((e) => mapToDetection(Map<String, dynamic>.from(e as Map))).toList(),
//       );
//     }
//   }
// }
