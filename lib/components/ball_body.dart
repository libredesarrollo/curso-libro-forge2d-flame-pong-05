import 'dart:math' as math;

import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:pong05/utils/game_constants.dart';

class BallBody extends BodyComponent with ContactCallbacks {
  BallBody() {
    renderBody = true;
  }

  final math.Random _random = math.Random();

  @override
  Body createBody() {
    final shape = Circle(radius: GameConstants.ballRadius);
    final bodyDef = BodyDef(
      linearVelocity: _initialVelocity(),
      position: Vector2.zero(),
      type: BodyType.dynamic,
      // isBullet activa el barrido de colisiones ( CCD ) para reducir el
      // tunneling cuando la bola alcanza su velocidad máxima.
      isBullet: true,
      userData: this,
    );
    final shapeDef = ShapeDef(
      density: GameConstants.ballDensity,
      material: SurfaceMaterial(
        friction: GameConstants.ballFriction,
        restitution: GameConstants.ballRestitution,
      ),
      // Al sobrescribir createBody() hay que activarlo manualmente,
      // si no, beginContact() nunca se dispara.
      enableContactEvents: true,
    );

    return world.createBody(bodyDef)..createShape(shape, shapeDef);
  }

  Vector2 _initialVelocity() {
    final directionX = _random.nextBool() ? 1.0 : -1.0;
    final directionY = _random.nextBool() ? 1.0 : -1.0;
    return Vector2(
      directionX * GameConstants.ballInitialSpeed * 0.6,
      directionY * GameConstants.ballInitialSpeed,
    );
  }

  @override
  void beginContact(Object other, Contact contact) {
    super.beginContact(other, contact);
    _applySpeedBoost();
  }

  void _applySpeedBoost() {
    // En Forge2D 0.15.3 los getters de Body devuelven copias desde FFI:
    // mutar currentVelocity.x no afecta al cuerpo, siempre hay que reasignar
    // el vector completo con el setter body.linearVelocity.
    final currentVelocity = body.linearVelocity;
    final currentSpeed = currentVelocity.length;
    if (currentSpeed == 0) {
      return;
    }

    // Incremento acotado: evita el crecimiento exponencial y el tunneling.
    final boostedSpeed = (currentSpeed * GameConstants.ballSpeedBoost).clamp(
      GameConstants.ballMinSpeed,
      GameConstants.ballMaxSpeed,
    );
    body.linearVelocity = currentVelocity.normalized() * boostedSpeed;
  }
}
