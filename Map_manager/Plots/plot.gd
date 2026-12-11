extends Node3D

class_name Plot

@export var nav: NavigationRegion3D

func rebake_nav_mesh():
	if nav:
		nav.bake_navigation_mesh()







#
