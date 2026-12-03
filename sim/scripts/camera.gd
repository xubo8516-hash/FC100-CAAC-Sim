extends Node3D
class_name SimCamera

enum View { THIRD, FOLLOW, FPV }

var view: int = View.THIRD
var fov := 56.0
# 固定考试视角：机位在中心桶正南 9m，人眼高度 1.70m；机位不跟随飞机平移。
const EXAM_ANCHOR := Vector3(0.0, 1.70, 9.0)
const EXAM_MAX_YAW := 45.0
const EXAM_PITCH_MIN := -14.0
const EXAM_PITCH_MAX := 12.0
# 第三人称跟随：机位吊在机尾后上方，位置与航向都平滑跟随机体。
const FOLLOW_DISTANCE := 9.0
const FOLLOW_ELEV_DEG := 12.0
const FOLLOW_LOOK_AHEAD := 1.8
const FOLLOW_POS_SMOOTH := 4.2
const FOLLOW_TGT_SMOOTH := 7.0
const FOLLOW_YAW_SMOOTH := 3.4
var orbit_yaw := 0.0        # 手动观察偏移（右键拖动），默认 0
var orbit_pitch := 0.0      # 手动俯仰偏移
var gimbal_pitch := -12.0   # FPV 云台俯仰
var gimbal_yaw := 0.0

var camera: Camera3D
var target_body: Node3D
var view_yaw := 0.0
var view_pitch := 0.0
var follow_yaw := 0.0
var follow_pos := Vector3.ZERO
var follow_target := Vector3.ZERO
var follow_ready := false
var _shake_amount := 0.0
var _shake_left := 0.0
var _shake_total := 0.0

func _ready() -> void:
	camera = Camera3D.new()
	camera.fov = fov
	camera.near = 0.05
	camera.far = 400.0
	add_child(camera)
	camera.current = true

func set_body(b: Node3D) -> void:
	target_body = b

func set_view(v: int) -> void:
	view = v
	# 切换视角时清掉上一次的手动观察偏移，避免不同机位角度互相污染。
	reset_orbit()
	if view == View.THIRD:
		fov = 56.0
	elif view == View.FOLLOW:
		fov = 62.0
	else:
		fov = 82.0
	camera.fov = fov

func toggle_view() -> void:
	# 固定考位 -> 第三人称跟随 -> FPV -> 固定考位
	set_view((view + 1) % 3)

func adjust_fov(delta: float) -> void:
	fov = clampf(fov + delta, 28.0, 118.0)
	camera.fov = fov

func adjust_orbit(dx: float, dy: float) -> void:
	if view == View.FPV:
		gimbal_pitch = clampf(gimbal_pitch - dy * 0.25, -90.0, 20.0)
		gimbal_yaw = clampf(gimbal_yaw - dx * 0.25, -60.0, 60.0)
	elif view == View.FOLLOW:
		orbit_yaw = clampf(orbit_yaw - dx * 0.35, -170.0, 170.0)
		orbit_pitch = clampf(orbit_pitch + dy * 0.22, -12.0, 50.0)
	else:
		orbit_yaw = clampf(orbit_yaw - dx * 0.35, -60.0, 60.0)
		orbit_pitch = clampf(orbit_pitch + dy * 0.22, -20.0, 20.0)

func adjust_distance(_delta: float) -> void:
	# 机位距离固定，滚轮只调整视场角。
	pass

func reset_orbit() -> void:
	orbit_yaw = 0.0
	orbit_pitch = 0.0
	gimbal_pitch = -12.0
	gimbal_yaw = 0.0
	view_yaw = 0.0
	view_pitch = 0.0
	follow_ready = false

func _exam_angles(body_pos: Vector3) -> Vector2:
	var target := body_pos + Vector3(0.0, 0.55, 0.0)
	var d := target - EXAM_ANCHOR
	var yaw := atan2(-d.x, -d.z)
	yaw = clampf(yaw, deg_to_rad(-EXAM_MAX_YAW), deg_to_rad(EXAM_MAX_YAW))
	var flat := Vector2(d.x, d.z).length()
	var pitch := atan2(d.y, maxf(flat, 0.01))
	pitch = clampf(pitch, deg_to_rad(EXAM_PITCH_MIN), deg_to_rad(EXAM_PITCH_MAX))
	return Vector2(yaw, pitch)

func _place_exam_camera(body_pos: Vector3, delta: float, snap: bool = false) -> void:
	var angles := _exam_angles(body_pos)
	var target_yaw := angles.x + deg_to_rad(orbit_yaw)
	var target_pitch := angles.y + deg_to_rad(orbit_pitch)
	target_pitch = clampf(target_pitch, deg_to_rad(EXAM_PITCH_MIN), deg_to_rad(EXAM_PITCH_MAX))
	if snap:
		view_yaw = target_yaw
		view_pitch = target_pitch
	else:
		view_yaw = lerp_angle(view_yaw, target_yaw, 1.0 - exp(-delta * 2.6))
		view_pitch = lerpf(view_pitch, target_pitch, 1.0 - exp(-delta * 2.2))
	var basis := Basis.from_euler(Vector3(view_pitch, view_yaw, 0.0))
	global_transform = Transform3D(basis, EXAM_ANCHOR)
	camera.fov = fov

func _place_follow_camera(body: Node3D, delta: float, snap: bool = false) -> void:
	var body_yaw := body.rotation.y
	var desired_yaw := body_yaw + deg_to_rad(orbit_yaw)
	var elev := deg_to_rad(FOLLOW_ELEV_DEG + orbit_pitch)
	var target := body.global_transform.origin + Vector3(0.0, 0.55, 0.0)
	var cam_pos := target + Vector3(
		sin(desired_yaw) * cos(elev) * FOLLOW_DISTANCE,
		sin(elev) * FOLLOW_DISTANCE,
		cos(desired_yaw) * cos(elev) * FOLLOW_DISTANCE
	)
	var fwd := Vector3(-sin(body_yaw), 0.0, -cos(body_yaw))
	var cam_look := body.global_transform.origin + Vector3(0.0, 0.40, 0.0) + fwd * FOLLOW_LOOK_AHEAD
	if snap or not follow_ready:
		follow_yaw = desired_yaw
		follow_pos = cam_pos
		follow_target = cam_look
		follow_ready = true
	else:
		# 位置跟得紧，镜头朝向稍慢，转动时能看到机体相对镜头转动。
		follow_yaw = lerp_angle(follow_yaw, desired_yaw, 1.0 - exp(-delta * FOLLOW_YAW_SMOOTH))
		follow_pos = follow_pos.lerp(cam_pos, 1.0 - exp(-delta * FOLLOW_POS_SMOOTH))
		follow_target = follow_target.lerp(cam_look, 1.0 - exp(-delta * FOLLOW_TGT_SMOOTH))
	follow_pos.y = maxf(follow_pos.y, 0.80)
	global_position = follow_pos
	if follow_target.distance_to(follow_pos) > 0.2:
		look_at(follow_target, Vector3.UP)
	camera.fov = fov

func add_shake(amount: float, duration: float = 0.45) -> void:
	_shake_amount = maxf(_shake_amount, amount)
	_shake_left = maxf(_shake_left, duration)
	_shake_total = maxf(_shake_total, duration)

func _apply_shake(delta: float) -> void:
	if _shake_left <= 0.0 or camera == null:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
		_shake_amount = 0.0
		return
	_shake_left -= delta
	var k := clampf(_shake_left / maxf(_shake_total, 0.01), 0.0, 1.0)
	var s := _shake_amount * k * k
	camera.h_offset = randf_range(-s, s)
	camera.v_offset = randf_range(-s, s)
	if _shake_left <= 0.0:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
		_shake_amount = 0.0

func snap_to(body: Node3D) -> void:
	if body == null:
		return
	_shake_left = 0.0
	_shake_amount = 0.0
	if camera:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
	var body_pos := body.global_transform.origin
	if view == View.FPV:
		var local_off := Vector3(0.0, 0.62, -1.66)
		global_transform = body.global_transform * Transform3D(Basis.from_euler(Vector3(deg_to_rad(gimbal_pitch), deg_to_rad(gimbal_yaw), 0)), local_off)
	elif view == View.FOLLOW:
		_place_follow_camera(body, 0.0, true)
	else:
		_place_exam_camera(body_pos, 0.0, true)
	camera.fov = fov

func update_from(body: Node3D, delta: float) -> void:
	if body == null:
		return
	var body_pos := body.global_transform.origin
	if view == View.FPV:
		var local_off := Vector3(0.0, 0.62, -1.66)
		var xf := body.global_transform * Transform3D(Basis.from_euler(Vector3(deg_to_rad(gimbal_pitch), deg_to_rad(gimbal_yaw), 0)), local_off)
		global_transform = xf
		camera.fov = fov
		_apply_shake(delta)
		return
	if view == View.FOLLOW:
		_place_follow_camera(body, delta, false)
		_apply_shake(delta)
		return
	_place_exam_camera(body_pos, delta, false)
	_apply_shake(delta)
