import 'package:flame/extensions.dart';

/// Valores centralizados del mundo físico y de las reglas de Pong.
/// Mantenerlos en un solo lugar permite ajustar la dificultad sin tocar
/// la lógica de los componentes.
class GameConstants {
  const GameConstants._();

  // World
  /// Escala de renderizado: 1 metro del mundo físico = 10 píxeles en pantalla.
  static const double pixelsPerMeter = 10;

  /// Sin gravedad: la pelota debe rebotar indefinidamente entre las paletas.
  static final Vector2 gravity = Vector2.zero();

  /// Tamaño lógico del campo en metros (80 x 60 m = 800 x 600 px).
  /// Con una cámara de resolución fija, las paredes y paletas se ubican igual
  /// en cualquier dispositivo, sin depender del tamaño físico de la pantalla.
  static const double viewWidth = 80;
  static const double viewHeight = 60;

  // Ball
  static const double ballRadius = 2;

  /// Densidad > 0 para que la bola tenga masa válida en Box2D v3.
  static const double ballDensity = 5;

  /// Fricción 0: evita que la pelota "se arrastre" al rozar paredes o paletas.
  static const double ballFriction = 0;

  /// Restitución 1: rebote elástico, sin pérdida de energía en el choque.
  static const double ballRestitution = 1;

  /// Velocidad del saque; el eje X se reduce al 60% para evitar tiros casi horizontales.
  static const double ballInitialSpeed = 35;

  /// Aumento suave por contacto (5x era exponencial e inestable).
  static const double ballSpeedBoost = 1.05;

  /// Tope inferior y superior de velocidad: evita tanto una bola casi quieta
  /// como el tunneling (atravesar paredes delgadas a alta velocidad).
  static const double ballMinSpeed = 25;
  static const double ballMaxSpeed = 80;

  // Paddle
  static const double paddleWidth = 8;
  static const double paddleHeight = 1;
  static const double paddleDensity = 5;

  /// Fricción alta para "agarrar" el contacto y restitución elástica.
  static const double paddleFriction = 1;
  static const double paddleRestitution = 1;

  /// Desplazamiento lateral en unidades del mundo por segundo.
  static const double paddleSpeed = 50;

  /// Inclinación máxima de la paleta en radianes (0.1 ≈ 5.7°).
  static const double paddleTiltAngle = 0.1;

  /// Separación respecto al borde superior/inferior (90% del semi-eje Y).
  static const double paddleYOffsetFactor = 0.9;

  // Wall
  static const double wallStrokeWidth = 1;
  static const double wallFriction = 0.3;
}
