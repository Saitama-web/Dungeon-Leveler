extends Node
var rarity=["5star","4star","3star","2star","1star",]
var type=["Weapon","Helmet","Pendant","Armour","Gloves","Boots"]
var main_stat = ["atk","hp","def","crit_rate","crit_dmg"]
var data_loaded = false
var bag=[]
var equipped=[]
var wish_count = 50
var inv_capacity= 1000
var total_gold = 0
var xp = 0
var save = false
var last_scene
var can_attack= true
var can_skill=true
var can_burst=true
var gem = 3
var bones = 0
var hud = false

#
#const s2 = preload("res://assets/ingame_items/equipable_icons/swords/sword_03a.png")
#const s1 = preload("res://assets/ingame_items/equipable_icons/swords/sword_03d.png")
#const s0 = preload("res://assets/ingame_items/equipable_icons/swords/sword_03e.png")
#const a2 = preload("res://assets/ingame_items/equipable_icons/armour/armor_01a.png")
#const a1 = preload("res://assets/ingame_items/equipable_icons/armour/armor_01d.png")
#const a0 = preload("res://assets/ingame_items/equipable_icons/armour/armor_01e.png")
#const r2 = preload("res://assets/ingame_items/equipable_icons/artifact/ring_03a.png")
#const r1 = preload("res://assets/ingame_items/equipable_icons/artifact/ring_02d.png")
#const r0 = preload("res://assets/ingame_items/equipable_icons/artifact/ring_02e.png")
#var swords=[s0,s1,s2]
#var armours=[a0,a1,a2]
#var artifacts=[r0,r1,r2]

const w1a =  "res://assets/icon/swords/basic sword 1.png"
const w2a =  "res://assets/icon/swords/Blessed Sword.png" 
const w3a =  "res://assets/icon/swords/Blossom Katana.png" 
const w4a =  "res://assets/icon/swords/Copper Battle Sword.png" 
const w5a =  "res://assets/icon/swords/Crimson Sword.png" 
const h1 =  "res://assets/icon/helmets/1b.png" 
const h2 =  "res://assets/icon/helmets/2.png" 
const h3 =  "res://assets/icon/helmets/3.png" 
const h4 =  "res://assets/icon/helmets/4.png" 
const h5 =  "res://assets/icon/helmets/5.png" 
const p1 =  "res://assets/icon/pendant/ring_03a.png" 
const p2 =  "res://assets/icon/pendant/ring_02c.png" 
const p3 =  "res://assets/icon/pendant/ring_02d.png" 
const p4 =  "res://assets/icon/pendant/ring_02e.png" 
const p5 =  "res://assets/icon/pendant/ring_02e.png" 
const a1 =  "res://assets/icon/armour/armor_01a.png" 
const a2 =  "res://assets/icon/armour/armor_01d.png" 
const a3 =  "res://assets/icon/armour/armor_01d.png" 
const a4 =  "res://assets/icon/armour/armor_01e.png" 
const a5 =  "res://assets/icon/armour/armor_01e.png" 
const g1 =  "res://assets/icon/gloves/gloves_01a.png" 
const g2 =  "res://assets/icon/gloves/gloves_01b.png" 
const g3 =  "res://assets/icon/gloves/gloves_01c.png" 
const g4 =  "res://assets/icon/gloves/gloves_01d.png" 
const g5 =  "res://assets/icon/gloves/gloves_01e.png" 

const b1 =  "res://assets/icon/boots/shield_03d.png" 
const b2 =  "res://assets/icon/boots/shield_03b.png" 
const b3 =  "res://assets/icon/boots/shield_03c.png" 
const b4 =  "res://assets/icon/boots/shield_03e.png" 
const b5 =  "res://assets/icon/boots/shield_03e.png" 


var w1=[w1a]
var w2=[w2a]
var w3=[w3a]
var w4=[w4a]
var w5=[w5a]

var item_type={
"weapon"=[w5,w4,w3,w2,w1],
"helmet"=[h5,h4,h3,h2,h1],
"pendant"=[p5,p4,p3,p2,p1],
"armour"=[a5,a4,a3,a2,a1],
"glove"=[g5,g4,g3,g2,g1],
"boot"=[b5,b4,b3,b2,b1]
}





var base_hp:=0.0
var base_atk:=0.0
var base_def:=0.0
var added_hp:=0.0
var added_atk:=0.0
var added_def:=0.0
var current_floor = 0
var player = null
var player_level=1
var enemy_level=0
var total_enemies_killed=0
var sound_on = false
var music_on = false

const BOSS = "res://tscn/characters/boss.tscn"
const DUMMY = "res://tscn/characters/dummy.tscn"
const ENEMY = "res://tscn/characters/enemy.tscn"
const PLAYER = "res://tscn/characters/player.tscn"
const BUTTON = "res://tscn/gui/button.png"
const DMG_NUM = "res://tscn/gui/dmg_num.tscn"
const P_BAR = "res://tscn/gui/p_bar.tscn"
const MAIN = "res://tscn/main.tscn"
const CARD = "res://tscn/objects/card.tscn"
const CHEST = "res://tscn/objects/chest.tscn"
const DROP = "res://tscn/objects/drop.tscn"
const INV_ITEM = "res://tscn/objects/inv_item.tscn"
const FLOOR = "res://tscn/pages/floor.tscn"
const INVENTORY = "res://tscn/pages/inventory.tscn"
const STATSVIEWER = "res://tscn/pages/statsviewer.tscn"
const STORE = "res://tscn/pages/store.tscn"
const UPGRADE = "res://tscn/pages/upgrade.tscn"
const WISHTREE = "res://tscn/pages/wishtree.tscn"
const REGION = "res://tscn/pages/region.tscn"
