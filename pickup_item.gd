extends Interactable

@export var item_name: String = "Coin"

func interact():
	print("Kamu mengambil item: " + item_name)
	
	queue_free()
