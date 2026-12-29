import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/services.dart';
import 'package:pong05/components/ball_body.dart';
import 'package:pong05/utils/game_constants.dart';

/// Identifica al jugador y deriva de él los controles y el signo de inclinación.
enum PlayerSide { bottom, top }

class PaddleBody extends BodyComponent with KeyboardHandler, ContactCallbacks {
  PaddleBody({
    required this.initialPosition,
    required this.side,
    Vector2? size,
  }) : size = size ??
            Vector2(GameConstants.paddleWidth, GameConstants.paddleHeight);

  final Vector2 initialPosition;
  final PlayerSide side;
  final Vector2 size;

  double _horizontalMove = 0;
  double _horizontalLimit = 0;
  int _targetTiltDirection = 0;
  int _currentTiltDirection = 0;

  @override
  Future<void> onLoad() async {
    _horizontalLimit = game.camera.visibleWorldRect.right;
    await super.onLoad();
  }

  @override
  Body createBody() {
    final shape = Polygon.box(size.x, size.y);
    // Cuerpo cinemático: lo desplazamos de forma controlada sin que las
    // fuerzas de la simulación (gravedad, impulsos) lo arrastren.
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.kinematic,
      userData: this,
    );
    final shapeDef = ShapeDef(
      density: GameConstants.paddleDensity,
      material: SurfaceMaterial(
        friction: GameConstants.paddleFriction,
        restitution: GameConstants.paddleRestitution,
      ),
      // Necesario para recibir beginContact() al sobrescribir createBody().
      enableContactEvents: true,
    );

    return world.createBody(bodyDef)..createShape(shape, shapeDef);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // clamp() mantiene la paleta dentro del campo; la nueva posición se
    // calcula una sola vez y se aplica junto con la rotación en un único
    // setTransform() por frame, evitando transformaciones redundantes.
    final nextX =
        (body.position.x + _horizontalMove * dt * GameConstants.paddleSpeed)
            .clamp(-_horizontalLimit, _horizontalLimit);
    final nextPosition = Vector2(nextX, body.position.y);

    if (_targetTiltDirection != _currentTiltDirection) {
      _currentTiltDirection = _targetTiltDirection;
    }

    // La paleta superior invierte el ángulo para que el rebote sea coherente.
    final tiltSign = side == PlayerSide.top ? -1.0 : 1.0;
    final angle =
        _currentTiltDirection * GameConstants.paddleTiltAngle * tiltSign;
    body.setTransform(nextPosition, Rot.fromAngle(angle));
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _horizontalMove = 0;

    final isLeftPressed = _isLeftKeyPressed(keysPressed);
    final isRightPressed = _isRightKeyPressed(keysPressed);

    // Si se presionan ambas direcciones a la vez, la paleta queda quieta.
    if (isRightPressed && !isLeftPressed) {
      _horizontalMove = 1;
    } else if (isLeftPressed && !isRightPressed) {
      _horizontalMove = -1;
    }

    return super.onKeyEvent(event, keysPressed);
  }

  bool _isLeftKeyPressed(Set<LogicalKeyboardKey> keysPressed) {
    return switch (side) {
      PlayerSide.bottom => keysPressed.contains(LogicalKeyboardKey.arrowLeft),
      PlayerSide.top => keysPressed.contains(LogicalKeyboardKey.keyA),
    };
  }

  bool _isRightKeyPressed(Set<LogicalKeyboardKey> keysPressed) {
    return switch (side) {
      PlayerSide.bottom => keysPressed.contains(LogicalKeyboardKey.arrowRight),
      PlayerSide.top => keysPressed.contains(LogicalKeyboardKey.keyD),
    };
  }

  @override
  void beginContact(Object other, Contact contact) {
    super.beginContact(other, contact);
    if (other is BallBody) {
      // Guardamos el lado del impacto respecto al centro de la paleta;
      // el ángulo se aplica en update() dentro del motor físico.
      _targetTiltDirection = other.body.position.x < body.position.x ? -1 : 1;
    }
  }
}
