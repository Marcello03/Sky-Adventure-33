extends Node3D

static var surfaces:Dictionary={}

func _ready():
	for part in find_children("*","MeshInstance3D",true,false):
		for i in part.mesh.get_surface_count():
			var label:String=part.mesh.surface_get_material(i).resource_name
			if not surfaces.has(label):
				var mat:=ShaderMaterial.new()
				mat.shader=preload("res://art/finds/keystone_flow.gdshader")
				mat.set_shader_parameter("layer",["Schiefer","Fassung","Rune","Kern","Licht"].find(label))
				surfaces[label]=mat
			part.set_surface_override_material(i,surfaces[label])
