## Godot has no MagicaVoxel Power unit. Scale just the HDR contribution so
## intermediate Power values clear the default glow threshold in Forward+.
const HDR_GAIN := 10.0

var properties: Dictionary
var type: String
var opacity := 1.0
var emission_scale: float
var material: StandardMaterial3D

func _init(attributes: Dictionary = {}, scale: float = 1.0):
	properties = attributes
	emission_scale = scale
	type = properties.get("_type", "_diffuse")
	# MagicaVoxel omits zero-valued fields even when the type stays selected.
	match type:
		"_glass", "_blend":
			var fallback := _value("_weight", 0.0) if type == "_glass" else 0.0
			var transmission := _value("_trans", _value("_alpha", fallback))
			opacity = 1.0 - clampf(transmission, 0.0, 1.0)
		"_media", "_cloud":
			# Approximate the Cloud density slider (0..0.1) with surface opacity.
			opacity = clampf(_value("_d", 0.0) * 10.0, 0.0, 1.0)

func _value(key: String, fallback: float) -> float:
	return float(properties.get(key, fallback))

func get_material(color: Color) -> StandardMaterial3D:
	if material != null:
		return material

	material = StandardMaterial3D.new()
	material.roughness = 1.0
	if type == "_diffuse":
		material.resource_name = "Diffuse"
		material.vertex_color_is_srgb = true
		material.vertex_color_use_as_albedo = true
		return material

	# Each special surface has exactly one palette color. Put it on the resource
	# so Godot can also show the correct tint in the material inspector.
	var label := "Cloud" if type == "_media" else type.trim_prefix("_").capitalize()
	material.resource_name = "%s #%s" % [label, color.to_html(false)]
	material.albedo_color = Color(color, opacity)

	if type in ["_metal", "_glass", "_blend"]:
		material.roughness = clampf(_value("_rough", 0.0), 0.0, 1.0)
		var specular := _value("_sp", 1.0 + _value("_spec", 0.5)) - 1.0
		material.metallic_specular = clampf(specular, 0.0, 1.0)
	if type in ["_metal", "_blend"]:
		var fallback := _value("_weight", 0.0) if type == "_metal" else 0.0
		material.metallic = clampf(_value("_metal", fallback), 0.0, 1.0)
		# Godot uses the base color as the metal's reflection multiplier. At
		# full specular, treat the palette channels as linear reflectance.
		var weight := material.metallic * material.metallic_specular
		var reflection := color.srgb_to_linear().lerp(color, weight)
		material.albedo_color = Color(reflection.linear_to_srgb(), opacity)

	if opacity < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if type in ["_glass", "_blend"]:
			# _ri is the refractive index, older _ior stores the offset from 1.
			var ior := _value("_ri", 1.0 + _value("_ior", 0.3))
			material.refraction_enabled = ior > 1.0
			material.refraction_scale = clampf(ior - 1.0, 0.0, 2.0) * 0.01

	var emission := 0.0
	if type == "_emit":
		emission = _value("_emit", _value("_weight", 0.0))
	elif type == "_blend":
		emission = _value("_emit", 0.0)
	if type in ["_glass", "_blend", "_media", "_cloud"] and properties.get("_media_type") == "_emit":
		emission = maxf(emission, _value("_d", 0.0) * 10.0)
	if emission > 0.0 and emission_scale > 0.0:
		var power := clampf(_value("_flux", 0.0), 0.0, 4.0)
		var ldr := clampf(_value("_ldr", 0.0), 0.0, 1.0)
		material.emission_enabled = true
		material.emission = Color(color.r, color.g, color.b)
		# Power zero and full LDR both retain the original unamplified emission.
		var hdr := (pow(2.0, power) - 1.0) * (1.0 - ldr) * HDR_GAIN
		material.emission_energy_multiplier = emission_scale * emission * (1.0 + hdr)
	return material
