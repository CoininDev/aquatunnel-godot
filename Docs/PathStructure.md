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
- Dependencies between siblings are injected via `@export` or resolved with `get_node_or_null`; missing optional dependencies must degrade gracefully (no hard errors).
- Avoid referencing another system's classes from a comp; prefer duck-typing (`"hp" in node`) or injection.
- Communication between systems goes through signals (e.g. `InventoryHolderComp.inventory_changed` observed by `GUI`) or high-level autoload methods (e.g. `World.sync_chunks`), not by walking another system's node tree.
