extends "effect_20000.gd"

#斧手锁定技
#【斧手】小战场，锁定技。战争开始时，你有 500 {斧手}。白刃战主将被攻击，进入单挑时，若你的 {斧手} 数量大于 0，你率 {斧手} 掩护主将撤出战斗，并与敌将开始白刃战。每日限1次。\n现有斧手：<var:1:0>。

const EFFECT_ID = 20460
const FLOW_BASE = "effect_" + str(EFFECT_ID)
const COST_AP = 4

func check_AI_perform_20000()->bool:
	if actor.get_hp() < 50:
		return false
	if me.action_point < COST_AP:
		return false
	var iwa = Global.load_script(DataManager.mod_path+"sgz_script/war/IWar_Attack.gd")
	var res = iwa.get_can_attack_actors(actorId)
	var candidates = check_combat_targets(res[0])
	if candidates.empty():
		return false
	var targetIds = Array(candidates)
	targetIds.shuffle()
	ske.targetId = targetIds[0]
	# 避免重复判断
	ske.cost_war_cd(1)
	return true

func effect_20460_AI_start() -> void:
	goto_step("confirmed")
	return

func effect_20460_start() -> void:
	if not assert_action_point(actorId, COST_AP):
		return
	var iwa = Global.load_script(DataManager.mod_path+"sgz_script/war/IWar_Attack.gd")
	var res = iwa.get_can_attack_actors(actorId)
	var targets = check_combat_targets(res[0])
	if not wait_choose_actors(targets, "选择攻击目标发动【{0}】"):
		return
	LoadControl.set_view_model(2000)
	return

func on_view_model_2000() -> void:
	wait_for_choose_actor(FLOW_BASE + "_selected", true)
	return

func effect_20460_selected() -> void:
	var msg = "消耗{0}点机动力\n可否？".format([COST_AP])
	play_dialog(actorId, msg, 2, 2001, true)
	return

func on_view_model_2001() -> void:
	wait_for_yesno(FLOW_BASE + "_confirmed", true)
	return

func effect_20460_confirmed() -> void:
	perform_cost()
	ske.set_war_skill_val(1, 1)
	ske.war_report()
	var msg = "{0}迫近，刀斧手齐上！".format([
		ske.target().get_name()
	])
	play_dialog(actorId, msg, 0, 2002)
	return

func on_view_model_2002() -> void:
	wait_for_skill_result_confirmation(FLOW_BASE + "_go")
	return

func effect_20460_go() -> void:
	start_battle_and_finish(actorId, ske.targetId)
	return

func perform_cost() -> void:
	ske.cost_war_cd(1)
	ske.cost_ap(COST_AP, true)
	return
