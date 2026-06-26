class_name HealthComp
extends Component
signal died
@export var hp = 100

func receive_damage(dam: int):
	if dam >= hp:
		die()
	else:
		hp -= dam

func die():
	died.emit()
