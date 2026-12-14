extends Node3D
const WHITE = "fff4d7"
const NAVY = "17234b"
const PINK = "ff536d"
const GOLD = "ffbd45"
const AQUA = "40fadb"
var materials = {}
var meshes = {}


func group(parent, p = Vector3.ZERO):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = p
	return n


func material(color, glow = 0., metal = 0.):
	var key = str(color, glow, metal)
	if not materials.has(key):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(color)
		m.metallic = metal
		m.roughness = .32
		if glow:
			m.emission_enabled = true
			m.emission = Color(color)
			m.emission_energy_multiplier = glow
		if m.albedo_color.a < 1:
			m.transparency = 1
		materials[key] = m
	return materials[key]


func shape(parent, mesh, p, size, color, glow = 0., metal = 0.):
	var n = MeshInstance3D.new()
	parent.add_child(n)
	n.mesh = mesh
	n.material_override = material(color, glow, metal)
	n.position = p
	n.scale = size
	return n


func orb(parent, p, size, color, g = 0., m = 0.):
	if not meshes.has("sphere"):
		var sphere = SphereMesh.new()
		sphere.radial_segments = 20
		sphere.rings = 12
		meshes.sphere = sphere
	return shape(parent, meshes.sphere, p, size, color, g, m)


func box(parent, p, size, color, g = 0.):
	if not meshes.has("cube"):
		meshes.cube = BoxMesh.new()
	return shape(parent, meshes.cube, p, size, color, g)


func disc(parent, p, r, h, color, g = 0., m = 0.):
	if not meshes.has("disc"):
		var cylinder = CylinderMesh.new()
		cylinder.height = 1
		cylinder.radial_segments = 24
		cylinder.top_radius = 1
		cylinder.bottom_radius = 1
		meshes.disc = cylinder
	return shape(parent, meshes.disc, p, Vector3(r, h, r), color, g, m)


func ring(parent, p, r, w, color, g = .6):
	var key = str(r, "/", w)
	if not meshes.has(key):
		var mesh = TorusMesh.new()
		mesh.outer_radius = r + w
		mesh.inner_radius = r - w
		mesh.rings = 64
		mesh.ring_segments = 6
		meshes[key] = mesh
	return shape(parent, meshes[key], p, Vector3.ONE, color, g)


func bar(parent, a, b, w, color, g = 0.):
	var n = disc(parent, (a + b) / 2, w, a.distance_to(b), color, g)
	n.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return n


func green(c):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var felt = ShaderMaterial.new()
	felt.shader = preload("res://art/felt.gdshader")
	felt.set_shader_parameter("tint", c.tint)
	st.set_material(felt)
	for i in c.stations.size() - 1:
		if c.fields.size() and c.fields[0][0] == "ferry" and c.stations[i][0] in [8.2, 10]:
			continue
		var a = c.world(c.edge(i, -1))
		var b = c.world(c.edge(i, 1))
		var d = c.world(c.edge(i + 1, -1))
		var e = c.world(c.edge(i + 1, 1))
		for p in [a, d, b, b, d, e]:
			st.add_vertex(p)
	st.generate_normals()
	var turf = MeshInstance3D.new()
	add_child(turf)
	turf.mesh = st.commit()
	for wall in c.walls:
		var a = c.world(wall[0])
		var b = c.world(wall[1])
		bar(self, a, b, .145, WHITE)
		bar(self, a + Vector3.UP * .14, b + Vector3.UP * .14, .032, GOLD, 1.)
		bar(self, a - Vector3.UP * .24, b - Vector3.UP * .24, .188, NAVY)
		bar(self, a - Vector3.UP * .42, b - Vector3.UP * .42, .045, AQUA, 1.)
	disc(self, c.world(c.cup, .008), .215, .012, "09112e")
	ring(self, c.world(c.cup, .014), .227, .014, WHITE)
	var flag = group(self, c.world(c.cup))
	disc(flag, Vector3(0, .84, 0), .017, 1.68, WHITE, .35)
	orb(flag, Vector3(0, 1.7, 0), Vector3.ONE * .11, GOLD)
	box(flag, Vector3(.31, 1.44, 0), Vector3(.62, .34, .03), PINK, .45)
	var props = []
	for o in c.props:
		var n = group(self)
		props.append(n)
		var r = o[3]
		disc(n, Vector3(0, .3, 0), r, .6, NAVY)
		ring(n, Vector3(0, .19, 0), r, .036, AQUA)
		orb(n, Vector3(0, .63, 0), Vector3(r * 2, .48, r * 2), PINK)
	return props
