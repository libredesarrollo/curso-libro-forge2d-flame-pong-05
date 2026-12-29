import 'package:flame/extensions.dart';

class GameConstants {
  const GameConstants._();

  // World
  static const double pixelsPerMeter = 10;
  static final Vector2 gravity = Vector2.zero();

  // Ball
  static const double ballRadius = 2;
  static const double ballDensity = 5;
  static const double ballFriction = 0;
  static const double ballRestitution = 1;
  static const double ballInitialSpeed = 35;
  static const double ballSpeedBoost = 1.05;
  static const double ballMinSpeed = 25;
  static const double ballMaxSpeed = 80;

  // Paddle
  static const double paddleWidth = 8;
  static const double paddleHeight = 1;
  static const double paddleDensity = 5;
  static const double paddleFriction = 1;
  static const double paddleRestitution = 1;
  static const double paddleSpeed = 50;
  static const double paddleTiltAngle = 0.1;
  static const double paddleYOffsetFactor = 0.9;

  // Wall
  static const double wallStrokeWidth = 1;
  static const double wallFriction = 0.3;
}
