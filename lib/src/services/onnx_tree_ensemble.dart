import 'dart:math' as math;
import 'dart:typed_data';

class _OnnxTreeNode {
  const _OnnxTreeNode({
    required this.featureId,
    required this.threshold,
    required this.isLeaf,
    required this.trueNodeId,
    required this.falseNodeId,
  });

  final int featureId;
  final double threshold;
  final bool isLeaf;
  final int trueNodeId;
  final int falseNodeId;
}

/// Evaluates an ONNX `TreeEnsembleClassifier` node parsed directly from
/// `xgboost_deepfake_model.onnx` bytes so inference works identically across
/// Web, desktop, and unit tests even when native ONNX Runtime plugins are absent.
class OnnxTreeEnsemble {
  OnnxTreeEnsemble._(
    this._trees,
    this._leafWeights, {
    required this.useLogistic,
  });

  final Map<int, Map<int, _OnnxTreeNode>> _trees;
  final Map<int, Map<int, double>> _leafWeights;
  final bool useLogistic;

  int get treeCount => _trees.length;

  static OnnxTreeEnsemble fromOnnxBytes(Uint8List data) {
    final model = _parseProtoMessage(data, 0, data.length);
    final graphBytes = model[7]?.first as Uint8List?;
    if (graphBytes == null) {
      throw const FormatException('Invalid ONNX model: missing graph');
    }
    final graph = _parseProtoMessage(graphBytes, 0, graphBytes.length);
    final nodeBytesList = graph[1];
    if (nodeBytesList == null || nodeBytesList.isEmpty) {
      throw const FormatException('Invalid ONNX graph: missing nodes');
    }

    Map<String, dynamic>? treeAttrs;
    for (final nb in nodeBytesList) {
      final node = _parseProtoMessage(nb as Uint8List, 0, nb.length);
      final opTypeBytes = node[4]?.first as Uint8List?;
      final opType =
          opTypeBytes != null ? String.fromCharCodes(opTypeBytes) : '';
      if (opType == 'TreeEnsembleClassifier') {
        treeAttrs = _parseNodeAttributes(node[5] ?? const []);
        break;
      }
    }

    if (treeAttrs == null) {
      throw const FormatException(
        'TreeEnsembleClassifier node not found in ONNX model',
      );
    }

    final nodeTreeIds = _asIntList(treeAttrs['nodes_treeids']);
    final nodeIds = _asIntList(treeAttrs['nodes_nodeids']);
    final featureIds = _asIntList(treeAttrs['nodes_featureids']);
    final values = _asDoubleList(treeAttrs['nodes_values']);
    final modes = _asStringList(treeAttrs['nodes_modes']);
    final trueNodeIds = _asIntList(treeAttrs['nodes_truenodeids']);
    final falseNodeIds = _asIntList(treeAttrs['nodes_falsenodeids']);

    final classTreeIds = _asIntList(treeAttrs['class_treeids']);
    final classNodeIds = _asIntList(treeAttrs['class_nodeids']);
    final classWeights = _asDoubleList(treeAttrs['class_weights']);
    final postTransform = (treeAttrs['post_transform'] as String?) ?? '';

    final trees = <int, Map<int, _OnnxTreeNode>>{};
    for (var i = 0; i < nodeTreeIds.length; i++) {
      final tid = nodeTreeIds[i];
      final nid = nodeIds[i];
      final mode = i < modes.length ? modes[i] : 'BRANCH_LT';
      trees.putIfAbsent(tid, () => <int, _OnnxTreeNode>{})[nid] =
          _OnnxTreeNode(
        featureId: i < featureIds.length ? featureIds[i] : 0,
        threshold: i < values.length ? values[i] : 0.0,
        isLeaf: mode == 'LEAF',
        trueNodeId: i < trueNodeIds.length ? trueNodeIds[i] : 0,
        falseNodeId: i < falseNodeIds.length ? falseNodeIds[i] : 0,
      );
    }

    final weights = <int, Map<int, double>>{};
    for (var i = 0; i < classTreeIds.length; i++) {
      final tid = classTreeIds[i];
      final nid = classNodeIds[i];
      weights.putIfAbsent(tid, () => <int, double>{})[nid] =
          i < classWeights.length ? classWeights[i] : 0.0;
    }

    return OnnxTreeEnsemble._(
      trees,
      weights,
      useLogistic: postTransform.toUpperCase() == 'LOGISTIC',
    );
  }

  double predictProbability(List<double> features) {
    var margin = 0.0;
    for (final entry in _trees.entries) {
      final tid = entry.key;
      final nodes = entry.value;
      var nid = 0;
      var guard = 0;
      while (guard++ < 256) {
        final node = nodes[nid];
        if (node == null) break;
        if (node.isLeaf) {
          margin += _leafWeights[tid]?[nid] ?? 0.0;
          break;
        }
        final val = (node.featureId >= 0 && node.featureId < features.length)
            ? features[node.featureId]
            : 0.0;
        nid = val < node.threshold ? node.trueNodeId : node.falseNodeId;
      }
    }

    if (useLogistic) {
      final prob = 1.0 / (1.0 + math.exp(-margin));
      return prob.clamp(0.0, 1.0);
    }
    return margin.clamp(0.0, 1.0);
  }

  static Map<String, dynamic> _parseNodeAttributes(List<dynamic> rawAttrs) {
    final result = <String, dynamic>{};
    for (final ab in rawAttrs) {
      final a = _parseProtoMessage(ab as Uint8List, 0, ab.length);
      final nameBytes = a[1]?.first as Uint8List?;
      if (nameBytes == null) continue;
      final name = String.fromCharCodes(nameBytes);
      final attrType = (a[20]?.first as int?) ?? 0;

      // ONNX AttributeType: 1=FLOAT, 2=INT, 3=STRING, 6=FLOATS, 7=INTS, 8=STRINGS
      if (attrType == 1 && a[2] != null) {
        result[name] = a[2]!.first as double;
      } else if (attrType == 2 && a[3] != null) {
        result[name] = a[3]!.first as int;
      } else if (attrType == 3 && a[4] != null) {
        result[name] = String.fromCharCodes(a[4]!.first as Uint8List);
      } else if (attrType == 6 && a[7] != null) {
        final items = a[7]!;
        if (items.first is Uint8List) {
          final bytes = items.first as Uint8List;
          final bd = ByteData.sublistView(bytes);
          final floats = <double>[];
          for (var off = 0; off + 4 <= bytes.length; off += 4) {
            floats.add(bd.getFloat32(off, Endian.little));
          }
          result[name] = floats;
        } else {
          result[name] = items.cast<double>();
        }
      } else if (attrType == 7 && a[8] != null) {
        final items = a[8]!;
        if (items.first is Uint8List) {
          final bytes = items.first as Uint8List;
          final ints = <int>[];
          var j = 0;
          while (j < bytes.length) {
            final res = _readVarint(bytes, j);
            ints.add(res.$1);
            j = res.$2;
          }
          result[name] = ints;
        } else {
          result[name] = items.cast<int>();
        }
      } else if (attrType == 8 && a[9] != null) {
        result[name] = a[9]!
            .map((e) => String.fromCharCodes(e as Uint8List))
            .toList(growable: false);
      }
    }
    return result;
  }

  static Map<int, List<dynamic>> _parseProtoMessage(
    Uint8List buf,
    int start,
    int end,
  ) {
    final fields = <int, List<dynamic>>{};
    var i = start;
    while (i < end) {
      final tagRes = _readVarint(buf, i);
      final tag = tagRes.$1;
      i = tagRes.$2;
      final fieldNo = tag >> 3;
      final wireType = tag & 7;

      dynamic value;
      if (wireType == 0) {
        final vRes = _readVarint(buf, i);
        value = vRes.$1;
        i = vRes.$2;
      } else if (wireType == 1) {
        final bd = ByteData.sublistView(buf, i, i + 8);
        value = bd.getFloat64(0, Endian.little);
        i += 8;
      } else if (wireType == 2) {
        final lenRes = _readVarint(buf, i);
        final len = lenRes.$1;
        i = lenRes.$2;
        value = Uint8List.sublistView(buf, i, i + len);
        i += len;
      } else if (wireType == 5) {
        final bd = ByteData.sublistView(buf, i, i + 4);
        value = bd.getFloat32(0, Endian.little);
        i += 4;
      } else {
        throw FormatException('Unsupported protobuf wireType $wireType');
      }

      fields.putIfAbsent(fieldNo, () => <dynamic>[]).add(value);
    }
    return fields;
  }

  static (int, int) _readVarint(Uint8List buf, int i) {
    var val = 0;
    var shift = 0;
    while (true) {
      final b = buf[i++];
      val |= (b & 0x7F) << shift;
      if ((b & 0x80) == 0) return (val, i);
      shift += 7;
    }
  }

  static List<int> _asIntList(dynamic v) =>
      v is List<int> ? v : const <int>[];

  static List<double> _asDoubleList(dynamic v) =>
      v is List<double> ? v : const <double>[];

  static List<String> _asStringList(dynamic v) =>
      v is List<String> ? v : const <String>[];
}
