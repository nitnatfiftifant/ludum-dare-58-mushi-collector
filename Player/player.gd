class_name Player extends CharacterBody3D

@export var attributes:Dictionary = {"speed" : 5.0, "jump_velocity" : 3.0, "sensitivity_mouse" : .015}

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

@onready var mat:StandardMaterial3D=%Scanner.material_override
@onready var ray_interactive: RayCast3D = %RayInteractive

@onready var collections_panel: Control = $UI/CollectionsPanel
@onready var collection_container: GridContainer = %CollectionContainer

var speed:float

var collections:Array[DataMushi]

@onready var s_icon:PackedScene=preload("uid://ctipmqm8ycj3g")

signal record_in_collection

var target:InteractiveObject : set = record

var scanner_charge:=100.0 : set = change_charge

func _ready() -> void:
	Global.player = self
	speed = attributes["speed"]
	mat.albedo_color = Color.from_hsv(0.0, 0.0, 1.0, 0)
	record_in_collection.connect(check_collection)

func change_charge(value):
	scanner_charge = value
	scanner_charge = clamp(scanner_charge, 0, 100)
	%ScannerCharge.text = str(scanner_charge)

func record(object):
	target = object
	if target:
		var result = target.interact()
		if result is DataMushi:
			if collections.has(result) == false:
				$UI/HUD/TakeLabel.visible = true
				await get_tree().create_timer(2.5).timeout
	if target:
		var result = target.interact()
		if result is DataMushi:
			if collections.has(result) == false:
				collection_append(result)
	$UI/HUD/TakeLabel.visible = false

func check_collection():
	if collections.size() == collection_container.get_child_count():
		print("Ты нашёл всё")
		%WinPanel.visible = true
		await  get_tree().create_timer(5).timeout
		get_tree().reload_current_scene()

func collection_append(value:DataMushi):
	if collections.has(value) == false:
		collections.append(value)
		for i in collection_container.get_children():
			if i.get_child_count() == 0:
				var icon:Icon=s_icon.instantiate()
				i.add_child(icon)
				icon.texture.texture = value.icon
				icon.focus_on_collect.connect(collections_panel.info_open.bind(value))
				icon.focus_off_collect.connect(collections_panel.info_close.bind(value))
				break
	record_in_collection.emit()

func end_scaning():
	var tween = create_tween()
	tween.tween_property(mat, "albedo_color", Color.from_hsv(0.0, 0.0, 1.0, 0), 1)
	speed = attributes["speed"]
	target = null

func _physics_process(delta: float) -> void:
	if mat.albedo_color.a >= 0.25:
		#if Input.is_action_just_pressed("interact"):
		#print("нажата")
		if ray_interactive.is_colliding():
			#print("можно взаимодействовать")
			var object = ray_interactive.get_collider() as InteractiveObject
			if not object:
				target = null
				return
			target = object
		else:
			target = null
	else:
		target = null
	
	if Input.is_action_pressed("active"):
		scanner_charge -= 40 * delta
	else:
		scanner_charge += 20 * delta
	
	if scanner_charge > 0:
		if Input.is_action_just_pressed("active"):
				if is_on_floor():
					speed = attributes["speed"] / 3
				var tween = create_tween()
				tween.set_ease(Tween.EASE_OUT_IN).set_trans(Tween.TRANS_QUAD)
				tween.tween_property(mat, "albedo_color", Color.from_hsv(0.0, 0.0, 1.0, 1.0), 1)
	else:
		end_scaning()
	if Input.is_action_just_released("active"):
		end_scaning()
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump"):
		velocity.y = attributes["jump_velocity"]

	var input_dir:Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * (attributes["sensitivity_mouse"] / 10))
		head.rotate_x(-event.relative.y * (attributes["sensitivity_mouse"] / 10))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))
