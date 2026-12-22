extends Area2D


var ornaments_on_tree = []



func _on_body_entered(body):
	if not body.is_in_group("ornaments"):
		return
		
	if not ornaments_on_tree.has(body):
		ornaments_on_tree.append(body)
		
	check_win()

	

func _on_body_exited(body: Node2D) -> void:
	ornaments_on_tree.erase(body)
	check_win()
	
func check_win():
	var active_ornaments = 0
	for ornament in ornaments_on_tree:
		if is_instance_valid(ornament) and not ornament.is_in_group("broken"):
			active_ornaments += 1
			
	if active_ornaments + Global.broken_ornaments >= 10:
		get_tree().change_scene_to_file("res://winner.tscn")
