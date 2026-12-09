extends Control

signal game_started
@onready var accept_audio=$AcceptAudio
@onready var timer=$Timer
@onready var score_label=$HUD/ScoreLabel
@onready var health_label=$HUD/HBoxContainer/HealthLabel
@onready var progress_bar=$HUD/HBoxContainer/ProgressBar
@onready var start_menu=$StartMenu
@onready var death_menu=$DeathMenu
@onready var menu_audio=$MenuAudio
@onready var main_audio=$MainAudio

@onready var score:float=0

@onready var health:int



@onready var game_is_happening=false

func _ready() -> void:
	$DeathMenu.visible=false

func _physics_process(delta: float) -> void:
	if(game_is_happening):
		score+=1
		score_label.text=str(round(score*10/60)/10)
		progress_bar.value=health
func start_scoring()->void:
	score=0
	game_is_happening=true


func _on_restart_button_pressed() -> void:
	print("hello")
	$ColorRect.hide()
	death_menu.hide()
	score=0
	start_scoring()
	accept_audio.play()
	game_started.emit()

func _on_start_button_pressed() -> void:
	$ColorRect.hide()
	start_menu.hide()
	start_scoring()
	accept_audio.play()
	game_started.emit()
func _on_player_died():
	$ColorRect.show()
	game_is_happening=false
	$DeathMenu/VBoxContainer/ScoreLabel.text="Score: "+str(score)
	death_menu.show()
