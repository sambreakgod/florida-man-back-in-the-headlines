extends RefCounted
# All files live beside the existing single save. Never rotate an unreadable
# primary into the last known-good backup.
const BACKUP = ".bak"
const PENDING = ".pending"


static func exists(path):
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + BACKUP)


static func read(path):
	if not FileAccess.file_exists(path):
		return null
	var data = ConfigFile.new()
	if data.load(path) != OK or not data.has_section("park"):
		return null
	# New files have an opening version and a final marker so even a cut
	# immediately after a syntactically complete line is detected.
	if data.has_section("checkpoint") and data.get_value("end", "complete", false) != true:
		return null
	if not data.has_section_key("park", "position") or not data.get_value("park", "position") is Vector3:
		return null
	for key in ["articles", "crazy", "cars", "friends", "broken"]:
		if not data.get_value("park", key, []) is Array:
			return null
	for key in ["last", "records", "photos", "editions"]:
		if not data.get_value("park", key, {}) is Dictionary:
			return null
	if not data.get_value("park", "truck", Transform3D.IDENTITY) is Transform3D:
		return null
	for key in ["yaw", "health", "damage", "hour", "reputation", "route"]:
		if typeof(data.get_value("park", key, 0)) not in [TYPE_INT, TYPE_FLOAT]:
			return null
	var cars = data.get_value("park", "cars", [])
	if cars.size() > 2:
		return null
	for car in cars:
		if not car is Array or car.size() < 2 or not car[0] is Transform3D or typeof(car[1]) not in [TYPE_INT, TYPE_FLOAT]:
			return null
	return data


static func write(path, data):
	var pending = path + PENDING
	data.set_value("end", "complete", true)
	if data.save(pending) != OK or read(pending) == null:
		return false
	var backup = path + BACKUP
	var rotated = read(path) != null
	if rotated and DirAccess.rename_absolute(path, backup) != OK:
		return false
	if DirAccess.rename_absolute(pending, path) == OK:
		return true
	# A backup is also usable directly by Continue if this rollback fails.
	if rotated:
		DirAccess.rename_absolute(backup, path)
	return false
