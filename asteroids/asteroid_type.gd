class_name AsteroidType extends Resource

@export var stats: Stats

@export_category("GFX")

@export var textures: Array[Texture]

@export var collision_shape: Shape2D

@export_category("Split Behaviour")

@export_range(0.0, 1.0,0.1) var split_chance: float

@export var max_new_asteroids: int
