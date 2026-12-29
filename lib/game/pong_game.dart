import 'dart:async';

import 'package:flame/camera.dart';
import 'package:flame/events.dart';
import 'package:flame/extensions.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:pong05/components/ball_body.dart';
import 'package:pong05/components/paddle_body.dart';
import 'package:pong05/components/wall_body.dart';
import 'package:pong05/utils/game_constants.dart';

class PongGame extends Forge2DGame with HasKeyboardHandlerComponents {
  PongGame()
      : super(
          gravity: GameConstants.gravity,
          metersToPixels: GameConstants.pixelsPerMeter,
          // Resolución fija: el campo siempre mide 80 x 60 metros en el mundo
          // físico, sin importar el tamaño o la orientación del dispositivo.
          camera: CameraComponent.withFixedResolution(
            width: GameConstants.viewWidth * GameConstants.pixelsPerMeter,
            height: GameConstants.viewHeight * GameConstants.pixelsPerMeter,
          ),
        );

  @override
  Future<void> onLoad() async {
    // Obligatorio en Forge2D / Box2D v3 antes de crear cualquier cuerpo.
    await super.onLoad();
    _addBall();
    _addPaddles();
    _addBoundaries();
  }

  void _addBall() {
    world.add(BallBody());
  }

  void _addPaddles() {
    final visibleRect = camera.visibleWorldRect;
    final bottomY = visibleRect.bottomRight.toVector2().y *
        GameConstants.paddleYOffsetFactor;
    final topY =
        visibleRect.topRight.toVector2().y * GameConstants.paddleYOffsetFactor;

    world.add(
      PaddleBody(
        initialPosition: Vector2(0, bottomY),
        side: PlayerSide.bottom,
      ),
    );
    world.add(
      PaddleBody(
        initialPosition: Vector2(0, topY),
        side: PlayerSide.top,
      ),
    );
  }

  void _addBoundaries() {
    world.addAll(createBoundaries(this));
  }
}
