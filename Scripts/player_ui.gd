extends Control

@onready var cooldown_bar = $VBoxContainer/CooldownBar
@onready var hearts_container = $VBoxContainer/HeartsContainer

func update_cooldown(progress: float):
	#print("UI recebeu progresso: ", progress, " para a barra: ", cooldown_bar)
	cooldown_bar.value = progress

func update_health(current_health: int):
	var hearts = hearts_container.get_children()
	for i in range(hearts.size()):
		if i < current_health:
			hearts[i].visible = true
		else:
			hearts[i].visible = false
