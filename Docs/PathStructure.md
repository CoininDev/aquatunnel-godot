# Path Structure
The storage of the game is divided by Systems.

## Each system
- Comps: Behaviour scripts meant to be attached as plain child Nodes of an entity
- Rescode: Scripts derived of "Resources"
- Res: Resource files
- Todo: Undone tasks
Some systems have their own type of things, which will be stored together in a subfolder
Any singleton or simple code is stored in root of system.

## Composition pattern
There is no custom component framework; Godot's node tree is the composition mechanism.
- Behaviours ("comps") are plain `Node`s added as direct children of the entity they act on (e.g. `Ludanto/HealthComp`).
- A comp that needs its entity exposes `@export var target` (injected in the editor) and falls back to `get_parent()`.
- Dependencies between siblings are injected via `@export` or resolved with `get_node_or_null` (see "Dependency injection and wiring").
- Avoid referencing another system's classes from a comp; prefer duck-typing (`"hp" in node`) or injection.
- Communication between systems goes through signals (e.g. `InventoryHolderComp.inventory_changed` observed by `GUI`) or high-level autoload methods (e.g. `World.sync_chunks`), not by walking another system's node tree.

## Dependency injection and wiring
- Every dependency a comp needs (sibling, entity or service) is an `@export var` typed generically (`Node`, `Node2D`, `Control`), with a fallback in `_ready()` (`get_parent()`, `get_node_or_null(CONST_NAME)`).
- Names used for lookups (sibling names, autoload paths like `^"/root/World"`) live in a `const` at the top of the script.
- Required dependency missing → `push_error` + early return (and `set_process(false)` where relevant).
- Optional dependency missing → degrade silently or with a single `push_warning`; never crash.
- When a dependency emits signals, connect/disconnect them in the `@export` setter (see `GUI.inventory_holder`), so re-injection at runtime keeps working.

## Dependencies between systems
- **BasicSystems** depends on no other system's classes. It talks to other systems only through duck-typed contracts (e.g. `GUI.inventory_holder` is any `Node` with `signal inventory_changed(inventory)` and an `inventory` property; `GUI.inventory_view` is any `Control` with `swift_inventory`).
- **Gameplay systems** (ItemSystem, DaemonSystem, WorldSystem, WeaponSystem, SnakeSystem...) may depend on BasicSystems, but never import concrete classes from each other.
- **ToolsSystem** only uses duck-typing (e.g. `DevMonitorComp.health_source` is any `Node` with `hp`) and its own `DevMonitor` autoload, looked up with `get_node_or_null`; without it, monitoring is disabled with a warning.
- The GUI is a regular scene, not an autoload: systems that need it receive it via `@export`.
- **Autoloads** are accessed behind stable, high-level APIs and should be injectable: e.g. `ChunkLoadComp` only computes the desired chunk set and calls `world.sync_chunks(data)`; `World` owns spawning/freeing internally. `ChunkLoadComp.world` defaults to the `World` autoload but accepts any node with the same API (useful for tests).
- Inter-system communication preferably goes through signals on nodes injected via `@export`.
- Goal: any system can be removed or tested in isolation; missing dependencies degrade gracefully with clear warnings.

### Known scene-level coupling
- `BasicSystems/GUI/GUI.tscn` instances a `SwiftGrid` (ItemSystem) as its inventory view. The script does not reference ItemSystem classes, but the scene does; removing ItemSystem requires replacing that node.
