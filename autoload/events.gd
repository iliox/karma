extends Node
## Global signal bus, so scenes can talk without holding references to each other.

signal karma_changed(value: int)
signal sickles_changed(count: int)
