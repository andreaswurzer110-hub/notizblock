import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Spalte in voller Breite, deren LETZTES Kind mindestens bis [minHeight]
/// nach unten reicht (seit 1.40.2).
///
/// Für den Notiztext im Editor: Das Textfeld wächst bis ans untere Ende des
/// Fensters, damit ein Klick irgendwo unter dem Text hineinführt wie im
/// Windows-Editor. Vorher war es nur 10 Zeilen hoch, darunter war leere
/// Fläche (Andi: „wenn ich in das Notizenfeld irgendwo unten hin klicke,
/// komm ich nicht rein“).
///
/// Bewusst ohne `IntrinsicHeight`/`SliverFillRemaining`: Die fragen die
/// Höhe des Textfelds über Intrinsics ab, und Flutter setzt dafür den ganzen
/// Notiztext bei jedem Zeichen ein zweites Mal.
class FillDownColumn extends MultiChildRenderObjectWidget {
  const FillDownColumn({
    super.key,
    required this.minHeight,
    required super.children,
  });

  /// So hoch ist die Spalte mindestens; das letzte Kind bekommt den Rest.
  final double minHeight;

  @override
  RenderFillDownColumn createRenderObject(BuildContext context) =>
      RenderFillDownColumn(minHeight);

  @override
  void updateRenderObject(
      BuildContext context, RenderFillDownColumn renderObject) {
    renderObject.minHeight = minHeight;
  }
}

class FillDownParentData extends ContainerBoxParentData<RenderBox> {}

class RenderFillDownColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, FillDownParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, FillDownParentData> {
  RenderFillDownColumn(this._minHeight);

  double _minHeight;
  double get minHeight => _minHeight;
  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! FillDownParentData) {
      child.parentData = FillDownParentData();
    }
  }

  // Alle Kinder in voller Breite untereinander; das letzte mindestens bis
  // [minHeight]. [layoutChild] legt aus (echt oder nur zum Messen).
  Size _layout(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints c) layoutChild, {
    void Function(RenderBox child, double y)? place,
  }) {
    final width = constraints.maxWidth;
    var y = 0.0;
    var child = firstChild;
    while (child != null) {
      final isLast = child == lastChild;
      final c = BoxConstraints(
        minWidth: width,
        maxWidth: width,
        minHeight: isLast ? math.max(0.0, _minHeight - y) : 0.0,
      );
      final childSize = layoutChild(child, c);
      place?.call(child, y);
      y += childSize.height;
      child = (child.parentData! as FillDownParentData).nextSibling;
    }
    return constraints.constrain(Size(width, math.max(y, _minHeight)));
  }

  @override
  void performLayout() {
    size = _layout(
      constraints,
      (child, c) {
        child.layout(c, parentUsesSize: true);
        return child.size;
      },
      place: (child, y) =>
          (child.parentData! as FillDownParentData).offset = Offset(0, y),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, (child, c) => child.getDryLayout(c));

  @override
  double computeMinIntrinsicWidth(double height) {
    var w = 0.0;
    var child = firstChild;
    while (child != null) {
      w = math.max(w, child.getMinIntrinsicWidth(double.infinity));
      child = (child.parentData! as FillDownParentData).nextSibling;
    }
    return w;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var w = 0.0;
    var child = firstChild;
    while (child != null) {
      w = math.max(w, child.getMaxIntrinsicWidth(double.infinity));
      child = (child.parentData! as FillDownParentData).nextSibling;
    }
    return w;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    var h = 0.0;
    var child = firstChild;
    while (child != null) {
      h += child.getMinIntrinsicHeight(width);
      child = (child.parentData! as FillDownParentData).nextSibling;
    }
    return math.max(h, _minHeight);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    var h = 0.0;
    var child = firstChild;
    while (child != null) {
      h += child.getMaxIntrinsicHeight(width);
      child = (child.parentData! as FillDownParentData).nextSibling;
    }
    return math.max(h, _minHeight);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
