extends Node

var ITEMS = {
	"pocion": {
		"name": "Poción",
		"description": "Cura [color=green]20 PS[/color].",
		"sprite": "res://assets/sprites/items/pocion.png",
		"type": "heart",
		"effect": {"heal": 20},
	},
	"venda": {
		"name": "Venda",
		"description": "Cura [color=green]10 PS[/color].",
		"sprite": "res://assets/sprites/items/venda.png",
		"type": "heart",
		"effect": {"heal": 10},
	},
	"vendaje_rapido": {
		"name": "Vendaje rápido",
		"description": "Cura [color=green]30 PS[/color].",
		"sprite": "res://assets/sprites/items/vendaje_rapido.png",
		"type": "heart",
		"effect": {"heal": 30},
	},
	"llave_hospital": {
		"name": "Llave del hospital",
		"description": "Abre la puerta del [color=yellow]sótano[/color].",
		"sprite": "res://assets/sprites/items/llave.png",
		"type": "keys",
	},
	"bisturi": {
		"name": "Bisturí",
		"description": "Arma ligera.\n[color=red]+5 daño[/color].",
		"sprite": "res://assets/sprites/items/bisturi.png",
		"type": "equipament",
		"effect": {"atk": 5},
	},
	"revolver": {
		"name": "Revólver",
		"description": "Arma de fuego.\n[color=red]+10 daño[/color].",
		"sprite": "res://assets/sprites/items/revolver.png",
		"type": "equipament",
		"effect": {"atk": 10},
	},
	"papel": {
		"name": "Papel arrugado",
		"description": "Un papel viejo con letras borrosas.",
		"sprite": "res://assets/sprites/items/papel.png",
		"type": "objects",
	},
	"moneda": {
		"name": "Moneda de oro",
		"description": "Una moneda antigua. Vale algo.",
		"sprite": "res://assets/sprites/items/moneda.png",
		"type": "objects",
	},
}
