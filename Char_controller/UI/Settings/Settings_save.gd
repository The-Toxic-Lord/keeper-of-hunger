extends Resource

class_name Settings_save

@warning_ignore("unused_private_class_variable")
@export_storage  var _settings := {resolution = 2, fullscreen = false, master = 100.0, sfx = 100.0, music = 100.0}
@export_storage var lang : String = "en"
@export_storage var locale_id : int = 0
