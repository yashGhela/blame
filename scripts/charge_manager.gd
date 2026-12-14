extends Node

@export var charge := 0

@export var hardmodeval = 700
@export var explosivemodeval = 950
@export var burnoutmodeval = 1000

@onready var charge_bar: ProgressBar = $"../CanvasLayer/ChargeBar"
@onready var state_label: Label = $"../CanvasLayer/StateLabel"

func _process(delta: float) -> void:
	charge_bar.value = charge
	
	if charge >= burnoutmodeval:
		Signalbus.burnoutmode.emit()
		timeout(4)
		state_label.text = "burnt out"
	elif charge >= explosivemodeval:
		Signalbus.explosivemode.emit()
		timeout(3)
		state_label.text = "explosive mode"
	elif charge >= hardmodeval:
		Signalbus.hardmode.emit()
		state_label.text = "hard mode"
	else:
		Signalbus.normalmode.emit()
		state_label.text = "normal mode"

func timeout(time: int) -> void:
	get_tree().create_timer(time).timeout.connect(func():
		charge = 0
		state_label.text = "normal mode"
		Signalbus.normalmode.emit()
	)
		
func increase_charge(amt: int) -> void:
	charge += amt
