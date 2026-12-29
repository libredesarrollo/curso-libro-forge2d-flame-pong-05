import 'package:flame/extensions.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:pong05/utils/game_constants.dart';

List<WallBody> createBoundaries(Forge2DGame game) {
  final visibleRect = game.camera.visibleWorldRect;
  final topLeft = visibleRect.topLeft.toVector2();
  final topRight = visibleRect.topRight.toVector2();
  final bottomRight = visibleRect.bottomRight.toVector2();
  final bottomLeft = visibleRect.bottomLeft.toVector2();

  return [
    WallBody(start: topLeft, end: topRight),
    WallBody(start: topRight, end: bottomRight),
    WallBody(start: bottomLeft, end: bottomRight),
    WallBody(start: topLeft, end: bottomLeft),
  ];
}

/// Pared estática del campo: no rota ni se mueve en update() para mantener
/// rebotes predecibles y no alterar la geometría del cuerpo estático.
class WallBody extends BodyComponent {
  WallBody({
    required this.start,
    required this.end,
  });

  final Vector2 start;
  final Vector2 end;

  @override
  Body createBody() {
    final shape = Segment(point1: start, point2: end);
    final shapeDef = ShapeDef(
      material: SurfaceMaterial(friction: GameConstants.wallFriction),
    );
    final bodyDef = BodyDef(
      userData: this,
      position: Vector2.zero(),
    );

    paint.strokeWidth = GameConstants.wallStrokeWidth;
    return world.createBody(bodyDef)..createShape(shape, shapeDef);
  }
}
