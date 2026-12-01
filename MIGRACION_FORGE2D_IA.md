# Guía de migración `flame_forge2d` 0.20.0 / `forge2d` 0.15.3 (Box2D v3) para Agentes IA

> **Contexto**: Desde `flame_forge2d: 0.20.0` y `forge2d: 0.15.3` (probado junto a `flame: 1.38.2` y Flutter 3.50.1), `forge2d` dejó de ser un port puro en Dart de Box2D 2.x y pasó a usar **bindings nativos de Box2D v3**. Casi toda la API de creación de cuerpos, shapes, filtros, contactos y cámara cambió.
>
> Usa esta guía como referencia directa para migrar proyectos antiguos de `flame_forge2d` sin volver a investigar el código fuente de los paquetes.

---

## Checklist rápido de cambios

1. **`Forge2DGame`**: `zoom:` → `metersToPixels:`, `onLoad()` devuelve `Future<void>` y debe ejecutar `await super.onLoad()` **al inicio**.
2. **Filtros de colisión**: `ContactFilter` / `setContactFilter` / `Fixture` desaparecieron → usar `world.customFilterCallback` (o `world.preSolveCallback`) con `Shape`.
3. **Shapes y Fixtures**: `FixtureDef` → `ShapeDef` + `SurfaceMaterial`; `PolygonShape` / `EdgeShape` → `Polygon.box(...)` / `Segment(...)`; `createFixture(...)` → `createShape(shape, shapeDef)`.
4. **Eventos de contacto (`ContactCallbacks`)**: si sobrescribes `createBody()`, **debes activar `enableContactEvents: true`** en `ShapeDef` o `beginContact`/`endContact` nunca se dispararán.
5. **Rotación fija**: `body.setTransform(pos, 0)` ahora exige `Rot` (`const Rot.identity()`), pero para evitar rotación es mejor usar `BodyDef(..., fixedRotation: true)` y quitar `setTransform` del `update`.
6. **Trampa crítica de `Vector2` (`linearVelocity`, `position`)**: los getters de `Body` devuelven copias nuevas desde C/FFI; `body.linearVelocity.x = ...` **no funciona**. Siempre reasigna el `Vector2` completo.
7. **Imports de teclado y UI**: evitar `package:flutter/src/services/raw_keyboard.dart` (usar `package:flutter/services.dart`); en Flutter >= 3.47 reemplazar `package:flutter/material.dart` por `package:material_ui/material_ui.dart` si aplica.

---

## 1. `Forge2DGame`: constructor y `onLoad()`

### Antes
```dart
class MyGame extends Forge2DGame {
  MyGame() : super(gravity: Vector2(0, 40), zoom: 10);

  @override
  FutureOr<void> onLoad() async {
    world.add(PlayerBody());
    ...
    return super.onLoad();
  }
}
```

### Después
```dart
class MyGame extends Forge2DGame {
  // Nota: el valor por defecto de metersToPixels es 100 (antes zoom era 10).
  // Mantén el mismo valor numérico si las posiciones/tamaños del proyecto asumían zoom: 10.
  MyGame() : super(gravity: Vector2(0, 40), metersToPixels: 10);

  @override
  Future<void> onLoad() async {
    // OBLIGATORIO: llamar y esperar super.onLoad() ANTES de crear cuerpos
    // o acceder a world.physicsWorld / callbacks (inicializa Box2D / WASM).
    await super.onLoad();

    world.add(PlayerBody());
    ...
  }
}
```

**Reglas clave:**
- El parámetro `zoom` fue reemplazado por `metersToPixels` en `Forge2DGame`.
- **Cuidado con el valor por defecto**: antes `zoom` era `10` por defecto; ahora `metersToPixels` es `100` por defecto. Si tu `Forge2DGame` antiguo no especificaba `zoom:`, debes pasar `metersToPixels: 10` explícitamente o todo se verá **10 veces más grande**.
- `Forge2DGame.onLoad()` retorna `Future<void>`, no `FutureOr<void>`.
- `await super.onLoad()` ejecuta `await initializeForge2D(...)`. Si creas cuerpos o tocas `world` antes, fallará en web/WASM o con mundos inválidos.

---

## 2. Filtros de colisión (`ContactFilter` → `customFilterCallback`)

En Box2D v3 / `forge2d 0.15.3` no existen `ContactFilter`, `Fixture` ni `physicsWorld.setContactFilter(...)`.

### Antes
```dart
world.physicsWorld.setContactFilter(CustomContactFilter(_playerBody));

class CustomContactFilter implements ContactFilter {
  final PlayerBody _playerBody;
  CustomContactFilter(this._playerBody);

  @override
  bool shouldCollide(Fixture fixtureA, Fixture fixtureB) {
    if (fixtureA.body.userData is PlayerBody &&
        fixtureB.body.userData is GroundBody &&
        _playerBody.movementType == MovementType.jump) {
      return false;
    }
    return true;
  }
}
```

### Después
```dart
world.customFilterCallback = (Shape shapeA, Shape shapeB) {
  final userDataA = shapeA.body.userData;
  final userDataB = shapeB.body.userData;
  if (((userDataA is PlayerBody && userDataB is GroundBody) ||
          (userDataA is GroundBody && userDataB is PlayerBody)) &&
      _playerBody.movementType == MovementType.jump) {
    return false;
  }
  return true;
};
```

**Notas importantes:**
- Verifica **ambos órdenes** (`A/B` y `B/A`), ya que Box2D v3 no garantiza cuál shape llega como `shapeA` o `shapeB`.
- Si necesitas desactivar colisiones **en cada step** mientras dos cuerpos ya están solapados (ej. plataformas one-way evaluadas por normal/velocidad), usa `world.preSolveCallback = (Shape shapeA, Shape shapeB, Vector2 normal) { ... }` y activa `enablePreSolveEvents: true` en el `ShapeDef` de los shapes involucrados.
- Tanto `customFilterCallback` como `preSolveCallback` corren dentro de `step()` y **no deben mutar el mundo**.

---

## 3. Cuerpos, Shapes y `ShapeDef` (`BodyComponent.createBody`)

Las clases antiguas (`PolygonShape`, `EdgeShape`, `CircleShape`, `FixtureDef`, `body.createFixture(...)`) fueron reemplazadas por `ShapeGeometry` + `ShapeDef` + `SurfaceMaterial` + `body.createShape(...)`.

### Geometrías equivalentes (`ShapeGeometry`)
| Forge2D antiguo | Forge2D 0.15.3 (`Box2D v3`) |
|---|---|
| `PolygonShape()..setAsBoxXY(hx, hy)` | `Polygon.box(hx, hy)` |
| `PolygonShape()..set(vertices)` | `Polygon(vertices)` |
| `EdgeShape()..set(p1, p2)` | `Segment(point1: p1, point2: p2)` |
| `CircleShape()..radius = r` | `Circle(radius: r, center: offset)` |
| `ChainShape` | `body.createChain(ChainDef(points: [...], ...))` (mín. 4 puntos) |

### Ejemplo de cuerpo estático (`GroundBody`)
```dart
@override
Body createBody() {
  final shape = Segment(point1: pos, point2: Vector2(pos.x + size.x, pos.y));
  final bodyDef = BodyDef(
    userData: this,
    position: Vector2.zero(),
    type: BodyType.static,
  );
  final shapeDef = ShapeDef(
    density: 0,
    material: SurfaceMaterial(friction: 0, restitution: 0),
  );

  return world.createBody(bodyDef)..createShape(shape, shapeDef);
}
```

### Ejemplo de cuerpo dinámico con `ContactCallbacks` (`PlayerBody`)
```dart
@override
Body createBody() {
  final position = Vector2.all(15);
  final shape = Polygon.box(3, 5);
  final bodyDef = BodyDef(
    position: position,
    type: BodyType.dynamic,
    userData: this,
    fixedRotation: true, // Evita usar body.setTransform(..., 0) en update()
  );
  final shapeDef = ShapeDef(
    density: 1, // En cuerpos dinámicos usar density > 0 (default = 1)
    material: SurfaceMaterial(friction: 0, restitution: 0),
    enableContactEvents: true, // OBLIGATORIO si sobrescribes createBody()
  );

  return world.createBody(bodyDef)..createShape(shape, shapeDef);
}
```

**Trampa crítica de `ContactCallbacks`:**
- `BodyComponent` solo activa `enableContactEvents = true` y `enableSensorEvents = true` automáticamente cuando usas las propiedades declarativas `bodyDef` y `shapeSpecs`.
- Si sobrescribes `createBody()`, **debes activar `enableContactEvents: true`** (y `enableSensorEvents: true` para sensores) manualmente en `ShapeDef`. Si lo olvidas, `beginContact` y `endContact` nunca se llamarán.
- Los antiguos `preSolve` y `postSolve` en `ContactCallbacks` ya no existen (ver `world.preSolveCallback` y `ShapeDef.enableHitEvents` + `physicsWorld.contactEvents.hit`).

---

## 4. Trampas silenciosas en tiempo de ejecución (sin error de compilación)

### A. Mutar `body.linearVelocity.x` o `body.position.x` NO hace nada
En `forge2d 0.15.3`, los getters de `Body` (`linearVelocity`, `position`, `worldCenterOfMass`, `localCenterOfMass`) leen desde FFI y **retornan una nueva instancia `Vector2(x, y)`**.

```dart
// INCORRECTO: muta un Vector2 temporal, el cuerpo en Box2D NO se entera
body.linearVelocity.x = _playerMove.x;

// CORRECTO: invoca el setter pasando un Vector2
body.linearVelocity = Vector2(_playerMove.x, body.linearVelocity.y);
```

### B. `body.setTransform(pos, angle)` ahora usa `Rot`
- Firma nueva: `void setTransform(Vector2 position, Rot rotation)`.
- Si realmente necesitas teletransportar el cuerpo: `body.setTransform(pos, const Rot.identity())` o `Rot.fromAngle(radians)`.
- Si antes llamabas `body.setTransform(body.position, 0)` dentro de `update(dt)` solo para bloquear la rotación, **elimínalo** y usa `fixedRotation: true` en `BodyDef`. Llamar `setTransform` en cada frame degrada la estabilidad y rendimiento del solver en Box2D v3.

### C. `density: 0` en cuerpos dinámicos
- En `ShapeDef`, el valor por defecto de `density` es `1`. Para `BodyType.dynamic`, mantén `density > 0` (por ejemplo `1`) para que tenga masa e inercia válidas bajo gravedad e impulsos.

---

## 5. Limpieza adicional (imports / Flutter moderno)

- **Teclado**: reemplazar `import 'package:flutter/src/services/raw_keyboard.dart';` por `import 'package:flutter/services.dart';` (evita el lint `implementation_imports` y exporta `KeyEvent` y `LogicalKeyboardKey`).
- **Material (`Flutter >= 3.47`)**: `package:flutter/material.dart` está deprecado en versiones recientes de Flutter (`3.47+`); usar `package:material_ui/material_ui.dart` cuando sea necesario (por ejemplo en `main.dart` o `test/widget_test.dart`). Si solo usas `KeyEvent` / `LogicalKeyboardKey`, `package:flutter/services.dart` basta sin importar `material_ui`.


---

## 6. Casos adicionales detectados en proyectos reales

- **Imports internos eliminados (`forge2d/src/...` y `keyboard_key.g.dart`)**:
  - `import 'package:forge2d/src/dynamics/body.dart';` dejó de existir en `forge2d 0.15.3`. Elimínalo; `package:flame_forge2d/flame_forge2d.dart` ya reexporta `Body`, `ShapeDef`, `SurfaceMaterial`, `Rot`, etc. (por lo mismo, `import 'package:flame_forge2d/body_component.dart';` también sobra).
  - `import 'package:flutter/src/services/keyboard_key.g.dart';` debe eliminarse junto con `raw_keyboard.dart` y reemplazarse por `import 'package:flutter/services.dart';`.
- **`Circle(radius: r)` sin `center`**: en `Circle(radius: r, center: offset)`, el parámetro `center` es opcional si el círculo está centrado en el origen del cuerpo (`Circle(radius: 2)`).
- **`ContactCallbacks` en cuerpos `kinematic` o `static`**: si un `BodyComponent` estático o cinemático sobrescribe `createBody()` e implementa `ContactCallbacks`, también necesita `enableContactEvents: true` en su `ShapeDef` para recibir `beginContact`/`endContact`.
