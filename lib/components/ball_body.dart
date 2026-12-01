import 'package:flame_forge2d/flame_forge2d.dart';

class BallBody extends BodyComponent with ContactCallbacks {
  BallBody() : super() {
    renderBody = true;
  }

  @override
  Body createBody() {
    final velocity = Vector2.random() - Vector2.random() * 500;

    final shape = Circle(radius: 2);
    final bodyDef = BodyDef(
        linearVelocity: velocity,
        position: Vector2(0, 0),
        type: BodyType.dynamic,
        userData: this);
    final shapeDef = ShapeDef(
      density: 5,
      material: SurfaceMaterial(friction: 1, restitution: 1),
      enableContactEvents: true,
    );

    return world.createBody(bodyDef)..createShape(shape, shapeDef);
  }

  @override
  void beginContact(Object other, Contact contact) {
    body.linearVelocity *= 5;

    super.beginContact(other, contact);
  }
}
