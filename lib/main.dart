import 'dart:async';

import 'package:flame/events.dart';
import 'package:flame/extensions.dart';
import 'package:flame/game.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pong05/components/ball_body.dart';
import 'package:pong05/components/bar_body.dart';
import 'package:pong05/utils/boundaries.dart';

class MyGame extends Forge2DGame with HasKeyboardHandlerComponents {
  MyGame() : super(gravity: Vector2.all(0), metersToPixels: 10);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    world.add(BallBody());

    // first player
    world.add(BarBody(
        Vector2(0, camera.visibleWorldRect.bottomRight.toVector2().y * .9)));

    // second player
    world.add(BarBody(
        Vector2(0, camera.visibleWorldRect.topRight.toVector2().y * .9),
        playerOne: false,
        tildInvert: true));

    world.addAll(createBoundaries(this));
  }
}

void main() {
  runApp(GameWidget(game: MyGame()));
}
