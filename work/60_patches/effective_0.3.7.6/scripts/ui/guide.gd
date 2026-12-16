extends RefCounted






static func tabs() -> Array:
	return [
		["basics", TranslationServer.translate("Lo básico"), "bash"], 
		["run", TranslationServer.translate("La partida"), "magnum_break"], 
		["damage", TranslationServer.translate("Daño"), "hammer_fall"], 
		["elements", TranslationServer.translate("Elementos"), "aspersio"], 
		["stats", TranslationServer.translate("Atributos"), "blessing"], 
		["speed", TranslationServer.translate("Crítico y ritmo"), "sonic_blow"], 
		["defense", TranslationServer.translate("Defensa"), "auto_guard"], 
		["status", TranslationServer.translate("Control y DoT"), "envenom"], 
		["monsters", TranslationServer.translate("Monstruos"), "provoke"], 

		["bestiary", TranslationServer.translate("Bestiario"), "owls_eye"], 
		["summons", TranslationServer.translate("Invocaciones"), "call_homunculus"], 
		["classes", TranslationServer.translate("Mecánicas de clase"), "union"], 
		["gear", TranslationServer.translate("Equipo y cartas"), "weapon_perfection"], 
		["eternal", TranslationServer.translate("Cartas Eternas"), "lex_aeterna"], 
		["words", TranslationServer.translate("Palabras de los textos"), "first_aid"], 
		["options", TranslationServer.translate("Opciones útiles"), "improve_concentration"], 
	]




static func split() -> bool:
	return _has("SKILL_SCALE")


static func _has(name: String) -> bool:
	return GameData.get_script().get_script_constant_map().has(name)


static func _num(name: String) -> float:
	return float(GameData.get_script().get_script_constant_map().get(name, 0.0))


static func _pct(v: float) -> String:
	return "%d%%" % roundi(v * 100.0)



static func _mult(v: float) -> String:
	return _dec(v, 2)



static func _dec(v: float, digits: int) -> String:
	var t: = String.num(v, digits)

	if t.ends_with(".0"):
		t = t.left(-2)
	return t.replace(".", ",") if TranslationServer.get_locale().substr(0, 2) in ["es", "pt", "ru", "de", "fr"] else t



static func _pctd(v: float) -> String:
	return _dec(v * 100.0, 2) + "%"




static func entries(tab: String) -> Array:
	return _entries(tab).filter( func(e): return str(e[0]) != "")


static func _entries(tab: String) -> Array:
	match tab:
		"classes":
			return _class_entries()
		"basics":
			return [
				[TranslationServer.translate("Ataque básico"), 
					TranslationServer.translate("El golpe de tu arma, solo y sin parar, al ritmo de tu ASPD. Cuando un texto dice «ataque básico» o «básico», habla solo de él: no de las habilidades.")], 
				[TranslationServer.translate("Habilidades"), 
					TranslationServer.translate("Lo que eliges al subir de nivel: Bash, Magnum Break, Magnus Exorcismus, Storm Gust... Se lanzan solas cada vez que terminan de recargarse. Bash es una habilidad, no un ataque básico.")], 
				[TranslationServer.translate("Pasivas"), 
					TranslationServer.translate("Habilidades que no se lanzan: mejoran algo siempre (Sword Mastery, Increase SP Recovery...). Una habilidad a Nv 5 con su pasiva aprendida evoluciona a su versión EX.")], 
				[TranslationServer.translate("Procs"), 
					TranslationServer.translate("Lo que cartas y equipo lanzan por su cuenta: «al atacar» sale de tu ataque básico, pero cuenta como proc, no como golpe básico; «al recibir un golpe», de los golpes que te dan. No ocupan ranuras de habilidad.")], 
				[TranslationServer.translate("Invocaciones"), 
					TranslationServer.translate("Lo que pelea a tu lado: Homúnculos, plantas, Pickies, Tarous, sombras... Mira su pestaña.")], 
				[TranslationServer.translate("Estados de control y DoT"), 
					TranslationServer.translate("Estados de control: aturdimiento, congelación, piedra y sueño. DoT (daño en el tiempo): veneno, quemadura y sangrado. Mira su pestaña.")], 
				[TranslationServer.translate("Jefes, élites y MVP"), 
					TranslationServer.translate("Los élites son monstruos más fuertes y brillantes; los jefes, los grandes del mapa; los MVP, el jefe final de cada mapa. Los estados de control (congelación, aturdimiento...) duran la mitad en los élites, y los jefes y MVP no los sufren.")], 
			]
		"run":
			var rare: Array = GameData.CHOICE_RARITY
			return [
				[TranslationServer.translate("El MVP"), 
					TranslationServer.translate("A los %d minutos aparece el MVP del mapa: vencerlo es la victoria. Mientras, sobrevive a la horda, sube de nivel y busca equipo.") % roundi(GameData.MVP_TIME / 60.0)], 
				[TranslationServer.translate("Subir de nivel"), 
					TranslationServer.translate("Eliges una mejora: una habilidad nueva, un nivel más de una que tienes o un atributo. Su rareza dice cuántos niveles da: común %d, rara %d, épica %d, y legendaria %d más +%d a todos los atributos. La SUE hace salir más raras.") % [
						int(rare[0].steps), int(rare[1].steps), int(rare[2].steps), int(rare[3].steps), int(rare[3].get("all_stats", 1))]], 
				[TranslationServer.translate("Reroll y destierro"), 
					TranslationServer.translate("Con las mejoras del Sabio en Prontera: R vuelve a tirar las opciones y B destierra una (no vuelve en esa partida). En la pausa, «Acumular mejoras» guarda las subidas para elegirlas cuando quieras.")], 
				[TranslationServer.translate("Ranuras"), 
					TranslationServer.translate("Llevas hasta %d habilidades y %d pasivas (+%d con el segundo oficio).") % [GameData.MAX_SKILLS, GameData.MAX_PASSIVES, GameData.JOB_EXTRA_PASSIVES]], 
				[TranslationServer.translate("Munición"), 
					(TranslationServer.translate("Los arqueros y pistoleros cambian el tipo de munición tocando el Carcaj.") if MouseWalk.touch()
						else TranslationServer.translate("Los arqueros y pistoleros cambian el tipo de munición con C / V (o haciendo clic en el Carcaj)."))
						+ " " + TranslationServer.translate("Empiezan con la munición normal; las de elemento salen de los cofres (cada uno puede traer una que te falte).")], 
				[TranslationServer.translate("Segundo oficio"), 
					TranslationServer.translate("A nivel %d eliges el segundo oficio de tu clase: cambia tu aspecto, abre sus habilidades y empiezas con una de ellas.") % GameData.JOB_CHANGE_LEVEL], 
				[TranslationServer.translate("Pactos de Gray"), 
					TranslationServer.translate("En Prontera: hasta %d pactos que cambian tu build (ataque básico, procs, invocaciones, DoT, una sola habilidad...). El precio es lo que dejas fuera. Valen en todas las partidas de esa clase.") % GameData.MAX_PACTS], 
				[TranslationServer.translate("Peligro"), 
					TranslationServer.translate("Lo eliges antes de cada partida: más peligro, más monstruos, más fuertes y mejores recompensas. Vencer al MVP en tu peligro más alto abre el siguiente. Pasado el %d vienen los niveles de Infierno.") % (GameData.DANGER_HELL_FROM - 1)], 
				[TranslationServer.translate("Endless Tower"), 
					TranslationServer.translate("Se abre al vencer a un MVP en %s. Entras con una de tus builds guardadas (la gasta) y subes piso a piso; tu récord da premios cada 10 pisos y más legendarios para tu Equipo inicial (pestaña Equipo y cartas).") % GameData.danger_name(GameData.TOWER_UNLOCK_DANGER - 1)], 
				[TranslationServer.translate("Al terminar"), 
					TranslationServer.translate("Con victoria te llevas %d objetos al Almacén Kafra gratis; si caes, uno pagando parte de tu zeny. Lo demás se vende solo. Los únicos y lo de la Endless Tower ya están en tu Almacén.") % GameData.KEEP_WIN
						+ " " + TranslationServer.translate("Tu build se guarda sola al terminar cada partida (las %d últimas); entrar a la Endless Tower con una la gasta.") % Save.TOWER_BUILDS_MAX], 
			]
		"damage":
			return [
				[TranslationServer.translate("Cómo se calcula un golpe"), 
					TranslationServer.translate("Daño de la habilidad o del arma × tu «Daño» × el multiplicador de su tipo (básico, habilidad, proc) × el elemento × el crítico si lo es.")], 
				[TranslationServer.translate("Daño (+X% daño)"), 
					TranslationServer.translate("Multiplica TODO tu daño: ataque básico, habilidades, procs, invocaciones y DoT.")], 
				[TranslationServer.translate("Daño básico"), 
					(TranslationServer.translate("Solo el ataque básico (y el veneno, la quemadura o el sangrado que aplica; en el World Boss, esos DoT no cuentan como ataque básico). Sube también con FUE: +%s por punto (con INT en las clases mágicas que pegan con ella).") if split()
						else TranslationServer.translate("Solo el ataque básico (y el veneno, la quemadura o el sangrado que aplica; en el World Boss, esos DoT no cuentan como ataque básico). Sube también con FUE: +%s por punto.")) % _pct(GameData.STR_DMG)], 
				[TranslationServer.translate("Daño de habilidades"), 
					TranslationServer.translate("Solo las habilidades. Las físicas suben +%s por punto de FUE y las mágicas +%s por punto de INT; algunas mezclan vida, Def, AGI o SUE. Su tarjeta lo dice en «Sube con». También sube lo que hacen por su cuenta algunos únicos: los que llevan la ficha «Daño de habilidades».") % [_pct(GameData.INT_SKILL_DMG), _pct(GameData.INT_SKILL_DMG)] if split()
						else TranslationServer.translate("Solo las habilidades, todas: +%s por punto de INT. También sube lo que hacen por su cuenta algunos únicos: los que llevan la ficha «Daño de habilidades».") % _pct(GameData.INT_SKILL_DMG)], 
				[TranslationServer.translate("+X% daño de habilidades"), 
					TranslationServer.translate("El del equipo, las cartas y las habilidades cuenta entero hasta +100%% y la mitad de ahí para arriba, y es un multiplicador propio: se multiplica con tu «Daño» (no se suma a él), encima de FUE e INT. +30%% = x%s, +100%% = x%s, +200%% = x%s.") % [_mult(GameData.skill_dmg_amp(0.3)), _mult(GameData.skill_dmg_amp(1.0)), _mult(GameData.skill_dmg_amp(2.0))]], 


				[TranslationServer.translate("Cartas de una habilidad que ya tienes"), 
					TranslationServer.translate("No la lanzan aparte: tu habilidad pega x(1 + %s × la probabilidad de la carta), por ejemplo Valkyrie Reginleif (6%%) → Magnus Exorcismus x%s. Es otro multiplicador propio: se multiplica con «Daño» y «Daño de habilidades». Varias cartas de la misma habilidad se suman entre ellas.") % [str(int(GameData.CARD_OWN_SKILL_DMG)), _mult(1.0 + 0.06 * GameData.CARD_OWN_SKILL_DMG)]], 
				[TranslationServer.translate("Daño de procs"), 
					TranslationServer.translate("Los procs «al atacar» crecen como tu ataque básico; los de «al recibir un golpe», con tu FUE y tu vida máxima. Todos crecen además con tu Base Lv: sus textos lo marcan con «×Lv». Los únicos con «×Lv» en su texto crecen como procs, y los que llevan la ficha «Daño de procs» también suben con él.")], 
				[TranslationServer.translate("Procs al recibir un golpe"), 
					TranslationServer.translate("Cada golpe que te llega tira su probabilidad, también si lo bloqueas (Guard) o se lo come un escudo (Kyrie, Endure...); los que esquivas (Miss, Lucky) no. Cada proc descansa %s s tras salir. Los hacen salir más Faith, el Gospel, Steel Body, el Pacto de Represalia y el equipo Bloody Knight.") % str(Player.PROC_HIT_CD)], 
				[TranslationServer.translate("Daño a MVP"), 
					TranslationServer.translate("Solo contra los MVP (y el Emperium del festival).")], 
				[TranslationServer.translate("Atq"), 
					TranslationServer.translate("En la ventana de estado: el daño de tu ataque básico. No cambia el de tus habilidades.")], 
				[TranslationServer.translate("Elementos"), 
					TranslationServer.translate("El elemento de tu golpe contra el del monstruo multiplica el daño: mira la pestaña Elementos.")], 
			]
		"elements":
			return [
				[TranslationServer.translate("Tabla de elementos"), 
					TranslationServer.translate("Fila: el elemento de tu ataque. Columna: el del monstruo. Verde, hace más daño; rojo, menos. Nunca baja del %s: siempre pega algo.") % _pct(GameData.MIN_ELEMENT_MULT), 
					"element_table"], 
				[TranslationServer.translate("Tu elemento"), 
					TranslationServer.translate("El de cada habilidad sale en su tarjeta. El del ataque básico lo da el arma (las flechas y balas en los arcos y armas de fuego), y Aspersio lo vuelve Sagrado.")], 
				[TranslationServer.translate("El del monstruo"), 
					TranslationServer.translate("El del jefe o MVP sale bajo su barra de vida, con lo que más le duele. Sobre cualquier monstruo sale «¡Eficaz!» si le haces más daño o «Resiste» si le haces menos.")], 
				[TranslationServer.translate("Combos de elementos"), 
					TranslationServer.translate("Un monstruo congelado se vuelve agua y el viento le hace ×1.75; uno de piedra se vuelve tierra y el fuego le hace ×1.5. Sale «¡Combo!».")], 
			]
		"stats":
			var out: = []
			for k in GameData.STATS:
				var s: Dictionary = GameData.STATS[k]
				out.append(["%s  ·  %s" % [TranslationServer.translate(str(s.name)), TranslationServer.translate(str(s.full))], TranslationServer.translate(str(s.desc))])
			if split():
				out.append([TranslationServer.translate("Sube con"), 
					TranslationServer.translate("Cada habilidad dice en su tarjeta con qué atributo crece. Las físicas con FUE, las mágicas con INT; las mixtas, con la mitad de cada uno.")])
			out.append([TranslationServer.translate("Área"), 
				(TranslationServer.translate("FUE e INT (la mayor de las dos) dan +%s de área por punto, hasta +%s. Lo que pasa del tope no se pierde: la mitad se vuelve daño de habilidades.") if split()
					else TranslationServer.translate("INT da +%s de área por punto, hasta +%s. Lo que pasa del tope no se pierde: la mitad se vuelve daño de habilidades.")) % [_pct(GameData.INT_AREA), _pct(GameData.AREA_MAX)]])
			return out
		"speed":
			return [
				[TranslationServer.translate("Crítico"), 
					TranslationServer.translate("Probabilidad de golpe crítico, hasta el 100%. Pueden ser críticos el ataque básico, las habilidades y los procs; el veneno nunca. Lo que pasa del 100% se vuelve daño crítico, punto por punto.")], 
				[TranslationServer.translate("Daño crítico"), 
					TranslationServer.translate("Cuánto pega un crítico (×1.5 al empezar). Desde ×%s todos tus críticos son ultra (×%s más); desde ×%s, uno de cada 4 es letal (×%s más y explota alrededor).") % [
						str(GameData.ULTRA_CRIT_AT), str(GameData.ULTRA_CRIT_BONUS), str(GameData.LETHAL_CRIT_AT), str(GameData.LETHAL_CRIT_BONUS)]], 
				[TranslationServer.translate("ASPD"), 
					TranslationServer.translate("La velocidad del ataque básico: cuanto más cerca de 200, más rápido. El tope es %d (un ataque cada %s s); lo que pasa del tope son golpes extra en cada ataque (el ×N junto al ASPD). AGI y «vel. de ataque» la suben.") % [roundi(200.0 - GameData.MIN_ATTACK_DELAY / 0.02), str(GameData.MIN_ATTACK_DELAY)]], 
				[TranslationServer.translate("Recarga"), 
					TranslationServer.translate("El tiempo entre dos lanzamientos de una habilidad. DES la baja en todas (%s por punto), AGI solo en las físicas (%s por punto), y el equipo con «-X%% recarga». Cada punto rinde algo menos que el anterior: nunca llega a cero.") % [_pct(GameData.DEX_HASTE), _pct(_num("AGI_SKILL_HASTE"))] if _has("AGI_SKILL_HASTE")
						else TranslationServer.translate("El tiempo entre dos lanzamientos de una habilidad. DES la baja en todas (%s por punto), y el equipo con «-X%% recarga». Cada punto rinde algo menos que el anterior: nunca llega a cero.") % _pct(GameData.DEX_HASTE)], 
				[TranslationServer.translate("Doble lanzamiento"), 
					(TranslationServer.translate("Cada punto de FUE (físicas) o INT (mágicas) da +%s de que una habilidad de ataque salga dos veces, hasta el %s.") if split()
						else TranslationServer.translate("Cada punto de INT da +%s de que una habilidad de ataque salga dos veces, hasta el %s.")) % ["%.1f%%" % (GameData.INT_DOUBLE * 100.0), _pct(GameData.INT_DOUBLE_MAX)]
						+ " " + TranslationServer.translate("Cada 100%% es un lanzamiento extra seguro: 100%% doble, 200%% triple y 300%% cuádruple; más no da nada (Professor: quíntuple con 400%%). En Sage y Professor, la parte de la FUE o la INT no tiene el tope del %s.") % _pct(GameData.INT_DOUBLE_MAX)], 
				[TranslationServer.translate("Duración"), 
					TranslationServer.translate("DES alarga lo que dura cada habilidad (+%s por punto) y mejora el efecto de las de apoyo: buffs, curaciones y barreras (+%s por punto).") % [_pct(GameData.DEX_DURATION), _pct(GameData.DEX_SUPPORT)]], 
				[TranslationServer.translate("DES en tus buffs de daño"), 
					TranslationServer.translate("Lo que tus propios buffs dan de daño (EDP, Meltdown, velocidad de ataque, crítico...) toma solo +%s por punto de DES. Las curaciones, las barreras y los buffs al grupo, el efecto entero.") % GameData.pct_text(GameData.DEX_SUPPORT * GameData.BUFF_DEX_DMG_SHARE)], 
			]
		"defense":
			return [
				[TranslationServer.translate("Def"), 
					TranslationServer.translate("Reduce todo el daño que recibes, también el mágico: Def ÷ (Def + %d). Cada punto rinde algo menos que el anterior.") % roundi(GameData.DEF_K)], 
				[TranslationServer.translate("VIT"), 
					TranslationServer.translate("Más vida, más regeneración y %s menos de daño recibido por punto (hasta %s).") % ["%.1f%%" % (GameData.VIT_DMG_CUT * 100.0), _pct(GameData.VIT_DMG_CUT_MAX)]], 
				[TranslationServer.translate("Resistencia a golpes normales"), 
					TranslationServer.translate("Un golpe normal (de un monstruo, o el golpe o disparo de un jefe o MVP; nunca sus habilidades ni mecánicas) te quita como máximo una parte de tu vida: %s en Peligro 1, %s en Peligro 15, %s en Infierno 10 y %s en Infierno 15 (élites, jefes y MVP x%s, hasta el 100%% antes de lo que suma el Infierno), y cada punto de Juramento %s más. Las torres y el Infinito la suben hasta el %s. La VIT la baja: %s por punto (hasta %s). Tu defensa se aplica después.") % [
						_pct(GameData.MOB_HIT_FROM), _pct(GameData.MOB_HIT_MID), _pct(GameData.mob_hit_share(GameData.DANGER_HELL_FROM + 9)), _pct(1.0 + 5.0 * GameData.HELL_HIT_STEP), str(GameData.MOB_HIT_TOUGH), _pct(GameData.OATH_HIT_STEP), _pct(1.0), _pct(GameData.HIT_RESIST_VIT), _pct(GameData.HIT_RESIST_MAX)]], 
				[TranslationServer.translate("Flee (esquiva)"), 
					TranslationServer.translate("Probabilidad de que un golpe falle, hasta el %s. Los jefes ignoran la mitad y los MVP el %s.") % [_pct(GameData.FLEE_CAP), _pct(GameData.MVP_FLEE_IGNORE)]], 
				[TranslationServer.translate("Lucky"), 
					TranslationServer.translate("Esquiva perfecta (SUE), hasta el %s: esquiva cualquier cosa, también golpes de MVP y mecánicas.") % _pct(GameData.PERFECT_DODGE_CAP)], 
				[TranslationServer.translate("Bloqueo (Guard)"), 
					TranslationServer.translate("Con escudo y una habilidad que bloquea (Auto Guard, Shield Mastery...). Un golpe bloqueado no te hace nada de daño (no es una reducción). Cada refinado del escudo suma +%s de probabilidad, hasta el %s. Contra los golpes de un MVP bloquea la mitad de veces.") % ["%s%%" % str(snappedf(GameData.BLOCK_PER_REFINE * 100.0, 0.1)), _pct(GameData.BLOCK_MAX)]], 
				[TranslationServer.translate("Escudos de vida"), 
					TranslationServer.translate("Barreras como Kyrie Eleison o Assumptio: se comen el daño antes que tu vida. Contra un MVP solo absorben el %s de cada golpe.") % _pct(1.0 - GameData.MVP_SHIELD_PIERCE)], 
				[TranslationServer.translate("Mecánicas"), 
					TranslationServer.translate("Los ataques especiales de MVP y eventos: rayos, zonas marcadas en el suelo, los peligros del Infierno. No se esquivan con Flee y el bloqueo los para menos: sal de la zona marcada. El Lucky sí las esquiva.")], 
				[TranslationServer.translate("Infierno"), 
					TranslationServer.translate("Sus peligros atraviesan el %s de los escudos y el Guard casi no los para. Quedarse quieto los empeora (+%s por golpe seguido en el mismo sitio): ¡muévete!") % [_pct(GameData.HELL_SHIELD_PIERCE), _pct(GameData.HELL_STILL_STEP)]], 
			]
		"status":
			var stg: = preload("res://scripts/core/stagger.gd")
			var rupture: Dictionary = GameData.PACTS.rupture.effects
			return [
				[TranslationServer.translate("Estados de control"), 
					TranslationServer.translate("Aturdimiento, congelación, piedra y sueño: el monstruo no se mueve ni pega. Duran como mucho %s s; los élites los sufren la mitad, y los jefes y MVP no los sufren (llenan su Aguante). Cuando uno termina, el monstruo no sufre otro durante %s s.") % [_mult(GameData.STATUS_MAX_TIME), _mult(GameData.STATUS_RESIST_TIME)]], 
				[TranslationServer.translate("Controles repetidos"), 
					TranslationServer.translate("Los jefes, los élites y los monstruos Feroces resisten los controles seguidos: el primero dura entero, el segundo ×%s, el tercero ×%s y después quedan inmunes («Inmune»), hasta %s s después del último que les entró (%s s lo que solo inmoviliza). En los élites, sobre su mitad.") % [_mult(GameData.CC_DR[1]), _mult(GameData.CC_DR[2]), _mult(GameData.CC_DR_RESET), _mult(GameData.CC_DR_RESET_SNARE)]], 
				[TranslationServer.translate("Congelación y piedra"), 
					TranslationServer.translate("El monstruo cambia de elemento: congelado es agua (el viento le hace ×%s), de piedra es tierra (el fuego le hace ×%s), y recibe al menos ×%s de cualquier elemento. Pueden caer sobre un monstruo aturdido (y en los %s s de descanso tras el aturdimiento); el sueño no.") % [_mult(1.75), _mult(1.5), _mult(GameData.STATUS_SHATTER), _mult(GameData.STATUS_RESIST_TIME)]], 
				[TranslationServer.translate("Sueño"), 
					TranslationServer.translate("Cada golpe que no sea un DoT es un crítico seguro con +%s de daño crítico (×%s pasa a ×%s), y el monstruo despierta a los %d golpes. Los DoT no son críticos ni lo despiertan.") % [_pct(GameData.SLEEP_CRIT_DMG), _mult(1.5), _mult(1.5 + GameData.SLEEP_CRIT_DMG), GameData.SLEEP_HITS]], 
				[TranslationServer.translate("Probabilidad de estados de control"), 
					TranslationServer.translate("Los bonos de probabilidad de estados de control suman puntos: una habilidad con 20%% y +15%% de bonos tiene un 35%%. Lo que pasa del 100%% no se pierde: cada 1%% de más lo alarga un 1%% y sube su tope de %s s igual, hasta el doble. En los jefes y MVP llena más el Aguante.") % _mult(GameData.STATUS_MAX_TIME)], 
				[TranslationServer.translate("Aguante y Castigo"), 
					TranslationServer.translate("Cada estado de control que le llegaría a un jefe o MVP llena su Aguante (la barra bajo su vida). Lleno, queda aturdido %s s × (1 + tu duración de estados de control), hasta %s s (%s s más con el Pacto de la Ruptura), y después no se llena durante %s s; cada barra siguiente es ×%s más grande (×%s con el Pacto del Yugo). Aturdido, recibe +%s de daño, y las habilidades con la marca Castigo (las que no ponen ningún estado) le hacen además +%s.") % [
						_mult(stg.STUN), _mult(stg.STUN_MAX), _mult(float(rupture.get("wing_stun", 1.0))), _mult(stg.LOCK), _mult(stg.GROW), _mult(stg.GROW - float(GameData.PACTS.yoke.effects.get("stagger_grow", 0.25))), 
						_pct(stg.BROKEN_DMG), _pct(GameData.PUNISH_DMG)]], 
				[TranslationServer.translate("Aguante en los élites"), 
					TranslationServer.translate("Los élites tienen barra de Aguante desde Infierno 12, con un pacto de Aguante (Martillo, Yugo o Ruptura) o con la regla de la Torre de Hel (allí también los Feroces).")], 
				[TranslationServer.translate("Daño en el tiempo (DoT)"), 
					TranslationServer.translate("Veneno, quemadura y sangrado: el daño que sigue después del golpe. Los jefes y MVP sí los sufren. El veneno es de elemento Veneno, la quemadura de Fuego y el sangrado Neutral: el veneno hace ×%s a Veneno, ×%s a No-muerto y Sombra, y ×%s a Sagrado.") % [_mult(0.25), _mult(0.5), _mult(0.75)]], 
				[TranslationServer.translate("Veneno"), 
					TranslationServer.translate("Se acumula: cada dosis suma una carga (hasta %d) y cada carga lo hace más fuerte, hasta ×%s. Además corroe: cada carga hace que el monstruo reciba un %s más de daño de todos. Con las cargas al tope, las dosis de más saltan al monstruo de al lado. Nunca es crítico.") % [GameData.POISON_MAX_STACKS, str(snappedf(GameData.POISON_GROW_MAX, 1)), _pct(GameData.POISON_CORRODE)]
						+ " " + TranslationServer.translate("El del ataque básico crece además con la velocidad: los golpes extra por ataque (el ×N junto al ASPD) lo hacen más fuerte.")
						+ " " + TranslationServer.translate("Crece con la reducción de recarga: cuanta más tengas, más seguido hace daño. Si el monstruo muere envenenado, el veneno pasa a los %d más cercanos con la mitad de sus cargas.") % GameData.POISON_DEATH_JUMPS], 
				[TranslationServer.translate("Quemadura"), 
					TranslationServer.translate("Rueda: cada llama suma el %s de su golpe al fuego del monstruo (las habilidades mágicas, un %s más) y lo que no ardió se suma a la nueva, sin límite; se apaga %s s después de la última. Cada llama nueva sobre uno que ya arde suma un Calor: +%s por Calor, sin tope, mientras no se apague.") % [_pct(GameData.BURN_IGNITE), _pct(GameData.BURN_MAGIC), _mult(GameData.BURN_TIME), _pct(GameData.BURN_HEAT)]
						+ " " + TranslationServer.translate("Crece mitad con el crítico y mitad con la reducción de recarga: aprovecha el %s de tu daño crítico según tu probabilidad de crítico (un %s en élites, jefes y MVP) y arde más cuanta más reducción de recarga tengas.") % [_pct(GameData.BURN_CRIT), _pct(GameData.BURN_CRIT_BOSS)]
						+ " " + TranslationServer.translate("Arde un %s más por cada monstruo ardiendo, hasta ×%s (con %d). Cada %s s salta sola a un vecino a %s m con el 50%% de su fuego, y si el monstruo muere ardiendo pasa a los %d más cercanos (a %s m) con la mitad.") % [
							_pct(GameData.BURN_CROWD), _mult(1.0 + GameData.BURN_CROWD_MAX), roundi(GameData.BURN_CROWD_MAX / GameData.BURN_CROWD), _mult(GameData.BURN_SPREAD_EVERY), _mult(GameData.BURN_SPREAD_RANGE), GameData.BURN_JUMPS, _mult(GameData.BURN_JUMP_RANGE)]], 
				[TranslationServer.translate("Sangrado"), 
					TranslationServer.translate("Al principio no hace nada: cada corte guarda el %s de su golpe. Al %dº corte (o a los %s s del último, o si el monstruo muere) estalla todo junto ×%s, y el %s del estallido salpica a los que estén a %s m.") % [_pct(GameData.BLEED_STORE), GameData.BLEED_BURST_AT, _mult(GameData.BLEED_TIME), _mult(GameData.BLEED_BURST_MULT), _pct(GameData.BLEED_SPLASH), _mult(GameData.BLEED_SPLASH_RANGE)]
						+ " " + TranslationServer.translate("Sus estallidos pueden ser críticos: crece con tu daño crítico.")], 
				[TranslationServer.translate("De qué crecen"), 
					TranslationServer.translate("Veneno, quemadura y sangrado crecen con el golpe que los aplica: el del ataque básico, con lo que sube el básico; el de una habilidad, con lo que sube esa habilidad. Más «Daño» los sube a todos.")], 
			]
		"monsters":


			var rows: = [[TranslationServer.translate("Familias"), 
				TranslationServer.translate("Muchos monstruos comunes hacen algo más que caminar hacia ti. Cada familia tiene su manera, una señal para verla venir y una respuesta. Los jefes, los élites y los MVP no son de ninguna.")]]
			for f in load("res://scripts/core/mob_traits.gd").guide():
				rows.append([str(f[0]), "%s\n%s" % [str(f[1]), str(f[2])]])
			return rows
		"summons":
			return [
				[TranslationServer.translate("De qué crecen"), 
					TranslationServer.translate("Pickies, Tarous, plantas, sombras y demás crecen con el nivel de su habilidad, con lo que sube esa habilidad (como cualquier otra) y con el «Daño de invocaciones». Tu «Daño» también los sube.")], 
				[TranslationServer.translate("Homúnculos"), 
					TranslationServer.translate("Crecen con tu ATK, FUE e INT y con el «Daño de invocaciones».")], 
				[TranslationServer.translate("Daño de invocaciones"), 
					TranslationServer.translate("Solo el de lo que invocas: no cambia tu ataque básico ni tus habilidades.")], 
			]
		"gear":
			var tiers: Array = GameData.ITEM_TIERS
			return [
				[TranslationServer.translate("Rareza"), 
					TranslationServer.translate("El color del nombre: gris, verde, azul y morado tienen de 0 a 3 ranuras para cartas, y los bonus de verde, azul y morado son los del gris por %s, %s y %s. Después vienen los legendarios, los únicos y las alas.") % [
						str(tiers[1].mult), str(tiers[2].mult), str(tiers[3].mult)]], 
				[TranslationServer.translate("Cartas"), 
					TranslationServer.translate("Las sueltan los monstruos (más los élites, jefes y MVP). En la partida se meten solas en una ranura libre del equipo de su tipo; si no hay, esperan en la bolsa de cartas, en la ventana de Equipo. Las del Álbum se equipan fuera de la partida, en sus huecos, y valen en todas.") if MouseWalk.touch()
						else TranslationServer.translate("Las sueltan los monstruos (más los élites, jefes y MVP). En la partida se meten solas en una ranura libre del equipo de su tipo; si no hay, esperan en la bolsa de cartas (Q). Las del Álbum se equipan fuera de la partida, en sus huecos, y valen en todas.")], 


				[TranslationServer.translate("Probabilidad de cartas"), 
					TranslationServer.translate("Todas las cartas, también la propia de un jefe (%s) o de un MVP (%s), suben con «%% de carta», con SUE (+%s por punto) y con la «probabilidad de drop» (Potencial estelar, Salón de los Einherjar), que además sube todo lo que suelta lo que matas.") % [
						"%s%%" % str(snappedf(GameData.BOSS_CARD_CHANCE * 100.0, 0.01)), "%s%%" % str(snappedf(GameData.MVP_CARD_CHANCE * 100.0, 0.1)), _pct(GameData.CARD_LUK_BONUS)]], 
				[TranslationServer.translate("Sets"), 
					TranslationServer.translate("Algunas piezas y cartas dan un bonus extra si las llevas juntas. Los sets legendarios tienen 4 piezas: 2 cualesquiera dan su bonus y las 4, uno mayor.")], 
				[TranslationServer.translate("Refinado"), 
					TranslationServer.translate("Hasta +%d con Oridecon (armas) y Elunium (lo demás). Cada nivel sube un %s los bonus del objeto. Las armas de nivel 1 son seguras hasta +%d (las de más nivel, algo menos) y el resto hasta +%d; más arriba puede fallar y bajar un nivel.") % [
						GameData.MAX_REFINE, _pct(GameData.REFINE_STAT_STEP), int(GameData.REFINE_SAFE.weapon), int(GameData.REFINE_SAFE.armor)]], 
				[TranslationServer.translate("Grado del arma"), 
					TranslationServer.translate("En Nakurusa, las armas del Almacén desde +%d suben de grado (D, C, B, A, S) con Oridecon y zeny: cada grado da más daño de todo (hasta %s en S). Puede fallar, pero solo pierdes lo pagado. El recuadro del arma brilla con el color de su grado.") % [
						GameData.GRADE_MIN_REFINE, _pct(float(GameData.WEAPON_GRADES[GameData.WEAPON_GRADES.size() - 1].dmg))]], 
				[TranslationServer.translate("Transmutación"), 
					TranslationServer.translate("En Nakurusa: diez comunes hacen un Enriched y cinco Enriched un HD (Mejorar); un Oridecon se cambia por un Elunium y al revés (Conversión); y todo se puede deshacer sin perder nada (Deshacer). De a 1, 10, 100 o todo lo que alcance.")], 
				[TranslationServer.translate("Engarzador y Refinador"), 
					TranslationServer.translate("Ponen cartas en las ranuras y refinan tu equipo en Prontera. ¿No están? Lee los carteles de SE BUSCA de la ciudad: dicen dónde rescatarlos.")], 
				[TranslationServer.translate("Inventario"), 
					TranslationServer.translate("«Equipar lo mejor al recogerlo» se pone solo lo que mejora lo tuyo. Auto-vender vende al recogerlas las rarezas marcadas. «Bloquear» protege un objeto de los filtros.")], 
				[TranslationServer.translate("Equipo inicial y Almacén Kafra"), 
					TranslationServer.translate("Lo que guardas en el Almacén Kafra se pone en el Equipo inicial de cada clase: empiezas cada partida con ello y nunca se pierde. Los únicos y lo que encuentras en la Endless Tower van directo al Almacén.")], 
				[TranslationServer.translate("Límite de legendarios"), 
					TranslationServer.translate("El Equipo inicial lleva %d legendario y %d único. Renacer la clase da +%d legendario, y la Endless Tower +1 en cada uno de los pisos %s. Las clases que no renacen tienen el de renacer desde el principio.") % [
						GameData.LOADOUT_MAX_LEGENDARY, GameData.LOADOUT_MAX_UNIQUE, GameData.REBIRTH_LEGEND_SLOTS, 
						", ".join(GameData.TOWER_REWARDS.keys().filter( func(fl): return str(GameData.TOWER_REWARDS[fl]) == "legend").map( func(fl): return str(fl)))]], 
			]
		"eternal":
			var fuse: Dictionary = GameData.FUSE_COST
			var unsock: Dictionary = GameData.ETERNAL_UNSOCKET_ZENY
			var cost: Array = GameData.SOCKET_COST
			var luck: Array = GameData.SOCKET_CHANCE
			var lcost: Array = GameData.SOCKET_COST_LEGENDARY
			var lluck: Array = GameData.SOCKET_CHANCE_LEGENDARY
			return [
				[TranslationServer.translate("Carta Eterna"), 
					TranslationServer.translate("Una copia de una carta que es tuya para siempre: va engarzada en una pieza de tu Almacén Kafra y te acompaña en cada partida que empieces con esa pieza. No ocupa los huecos de cartas del Álbum.")], 
				[TranslationServer.translate("Cómo se hace"), 
					TranslationServer.translate("En el Álbum, funde copias de una misma carta: %d de una carta normal, %d de la de un jefe o %d de la de un MVP dan 1 Carta Eterna.") % [
						int(fuse.normal), int(fuse.boss), int(fuse.mvp)]], 
				[TranslationServer.translate("Abstract, el Engarzador"), 
					TranslationServer.translate("Es quien abre huecos y engarza las cartas. Se le rescata en la quest «%s» de %s: llévalo hasta la salida (también en modo difícil). Después te espera en Prontera.") % [
						TranslationServer.translate(str(GameData.QUESTS.orc_dun.name)), TranslationServer.translate(str(GameData.STAGES.orc_dun.name))]], 
				[TranslationServer.translate("Abrir un hueco"), 
					TranslationServer.translate("En el equipo normal, %d hueco más como mucho: de %s a %s zeny según su rareza y un %s, %s o %s de éxito. En los legendarios, hasta %d: %s y %s zeny más minerales enriquecidos de jefes y MVP, con un %s y un %s de éxito. Si falla, pagas, pero la pieza no se pierde.") % [
						GameData.SOCKET_MAX_EXTRA, str(int(cost.min())), str(int(cost.max())), _pct(luck[0]), _pct(luck[1]), _pct(luck[2]), 
						GameData.SOCKET_MAX_LEGENDARY, str(int(lcost[0])), str(int(lcost[1])), _pct(lluck[0]), _pct(lluck[1])]], 
				[TranslationServer.translate("Engarzar y quitar"), 
					TranslationServer.translate("En Abstract, haz clic en el hueco «+» de la pieza y elige una Carta Eterna libre: cada copia va en una sola pieza. Quitarla cuesta %d zeny (normal), %d (jefe) o %d (MVP), y la carta vuelve a tu colección.") % [
						int(unsock.normal), int(unsock.boss), int(unsock.mvp)]], 
				[TranslationServer.translate("En la partida"), 
					TranslationServer.translate("Las Cartas Eternas van primero y no se pueden quitar ni cambiar; las cartas que encuentres solo entran en los huecos que queden libres. Los huecos de las alas solo aceptan cartas de MVP.")], 
			]
		"words":
			return [
				[TranslationServer.translate("«Ataques» y «golpes»"), 
					TranslationServer.translate("«Ataque básico» es solo el de tu arma. «Habilidades» son las que eliges al subir. «Todos tus golpes» o «todo tu daño» incluye las dos cosas.")], 
				[TranslationServer.translate("Al atacar / al recibir un golpe"), 
					TranslationServer.translate("Cuándo salta un proc: con tu ataque básico, o cuando un monstruo te pega.")], 
				[TranslationServer.translate("×Lv"), 
					TranslationServer.translate("Crece con tu Base Lv de la partida (no con el nivel de la habilidad): +%s por nivel hasta el %d (×%s a Nv %d) y +%s por nivel después.") % [
						_pctd(GameData.PROC_LEVEL_DMG), GameData.PROC_LEVEL_SOFT, _dec(GameData.proc_level_mult(GameData.PROC_LEVEL_SOFT), 3), GameData.PROC_LEVEL_SOFT, _pctd(GameData.PROC_LEVEL_DMG_LATE)]], 
				[TranslationServer.translate("EX"), 
					TranslationServer.translate("La versión evolucionada de una habilidad: llévala a Nv 5 y aprende su pasiva.")], 
				[TranslationServer.translate("Sube con") if split() else "", 
					TranslationServer.translate("El atributo que hace crecer esa habilidad.")], 
				[TranslationServer.translate("Legendario y único"), 
					TranslationServer.translate("Equipo con un efecto que cambia cómo juegas. Los únicos son aún más raros y van directos a tu Almacén Kafra.")], 
				[TranslationServer.translate("Equipo inicial"), 
					TranslationServer.translate("Lo que pones desde el Almacén Kafra: empiezas cada partida con ello y nunca se pierde.")], 
				[TranslationServer.translate("Vida máx. y vida"), 
					TranslationServer.translate("«+X% vida máx.» sube tu vida en un porcentaje; «+X vida», en una cantidad fija. «vida/s» es lo que te curas solo cada segundo.")], 
				[TranslationServer.translate("EXP, zeny e imán"), 
					TranslationServer.translate("Más experiencia y más zeny de los monstruos; el imán es el radio desde el que recoges lo que hay en el suelo.")], 
				[TranslationServer.translate("Proyectiles"), 
					TranslationServer.translate("«+1 a todo lo que lanzas»: una flecha, bala, rayo o golpe más en las habilidades que lanzan varios.")], 
				[TranslationServer.translate("Porcentaje de atributos"), 
					TranslationServer.translate("«+X% STR» (o AGI, VIT...) sube ese atributo en un porcentaje de lo que tienes; «+X% a todos los atributos», a los seis.")], 
				[TranslationServer.translate("Por cada 10 pisos"), 
					TranslationServer.translate("«Por cada 10 pisos de tu récord en la torre»: crece con el piso más alto que alcanzaste en la Endless Tower.")], 

				[TranslationServer.translate("[×]"), 
					TranslationServer.translate("[×] multiplica tu daño aparte de los «+X%%» comunes; los bonos del mismo tipo se suman entre sí aunque los dos digan [×]: el Pacto de la Ruptura (+%s) y el %s de siempre contra un jefe aturdido por el Aguante dan ×%s. «+X%%» sin marca se suma con los demás bonos del mismo tipo (también los %% de atributos; las líneas de Potencial cuentan como máximo 60%%).") % [
						_pct(float(GameData.PACTS.rupture.effects.wing_broken)), _pct(preload("res://scripts/core/stagger.gd").BROKEN_DMG), _mult(1.0 + preload("res://scripts/core/stagger.gd").BROKEN_DMG + float(GameData.PACTS.rupture.effects.wing_broken))]], 
				[TranslationServer.translate("[×] que se suman entre sí"), 
					TranslationServer.translate("Cada grupo se suma dentro y multiplica con todo lo demás. Contra un jefe aturdido por el Aguante: el 30% de siempre, el Pacto de la Ruptura, Asprika, Marine Sphere, Turtle Knight, Berrinche y el Potencial. Contra estados de control: Lord Kaho's Horn, Sueño de Morfeo, Morpheus's Bracelet, el Pacto Glacial, Kraken, Banshee y Gibbet. Poder de procs: el Pacto de Sobrecarga, Anillos de Llama, Kiel D-01 e Intimidate. Ventaja de elemento: el Pacto de la Afinidad, Bradium y Stormy Knight. Daño a jefes: Vanberk, Fallen Bishop, Gloom Under Night y el Potencial. Y Orc Hero Helm con Book of the Dead.")
						+ " " + TranslationServer.translate("Altares: los de Hel y Baldur, el Pacto de Hel, Valhalla y Lucile.")], 
				[TranslationServer.translate("«+X%» y «×N»"), 
					TranslationServer.translate("«+X%» se suma con los demás bonos del mismo tipo; «×N» multiplica todo tu daño.")], 
				[TranslationServer.translate("Bonus que se suman"), 
					TranslationServer.translate("Varios «+X% daño» se suman entre sí; lo que se multiplica son los tipos distintos: daño × daño de habilidades (o básico) × elemento × crítico. Cada golpe varía además un ±10% al azar.")], 
			]
		"options":
			return [


				[TranslationServer.translate("¿Pocos FPS?"), 
					TranslationServer.translate("En Opciones > Gráficos baja la «Cantidad de efectos» o la opacidad de tus efectos (también desde la pausa), o activa el «Modo rendimiento».")
					if OS.has_feature("mobile") or OS.has_feature("web") else
					TranslationServer.translate("En Opciones > Gráficos baja la «Cantidad de efectos» o la opacidad de tus efectos (también desde la pausa), o activa el «Modo rendimiento». Si sigue lento, se traba o se congela, prueba otro «Renderizador»: recomendamos Vulkan u OpenGL (se aplica al reiniciar el juego).")], 
			]
	return []




static func _class_entries() -> Array:
	var out: = []
	for f in _classes():
		var jobs: Array = str(f[0]).split(" / ")
		var lines: Array = (f[2] as Array).duplicate()
		for id in GameData.CLASS_RULES:
			var r: Dictionary = GameData.CLASS_RULES[id]
			var who: Array = r.get("who", [])
			if who.is_empty() or not jobs.has(str(who[0])):
				continue
			lines.append("• %s — %s «%s»: %s" % [" / ".join(who.map( func(j): return TranslationServer.translate(str(j)))), TranslationServer.translate("Regla de clase"), 
				TranslationServer.translate(str(r.name)), TranslationServer.translate(str(r.desc))])
		out.append([" / ".join(jobs.map( func(j): return TranslationServer.translate(str(j)))), "\n".join(lines)])
	return out






static func class_families() -> Array:
	var out: = []
	for f in _classes():
		var jobs: Array = str(f[0]).split(" / ")
		var lines: = []



		var into: = -1
		for i in out.size():
			if (out[i].get("base", "") == "Archer" and jobs[0] == "Bard") or (out[i].get("base", "") == "Merchant" and jobs[0] == "Alchemist"):
				into = i
		for raw in f[2]:
			var ln: = _class_line(str(raw))
			if into >= 0 and str(ln.who) == "":
				ln.who = " / ".join(jobs.map( func(j): return TranslationServer.translate(str(j))))
			lines.append(ln)
		var rules: = []
		for id in GameData.CLASS_RULES:
			var r: Dictionary = GameData.CLASS_RULES[id]
			var who: Array = r.get("who", [])
			if who.is_empty() or not jobs.has(str(who[0])):
				continue
			rules.append({"who": " / ".join(who.map( func(j): return TranslationServer.translate(str(j)))), 
				"title": TranslationServer.translate(str(r.name)), "text": TranslationServer.translate(str(r.desc))})
		if into >= 0:
			(out[into].jobs as Array).append_array(jobs.map( func(j): return TranslationServer.translate(str(j))))
			(out[into].lines as Array).append_array(lines)
			(out[into].rules as Array).append_array(rules)
			continue
		out.append({"base": str(jobs[0]), "name": TranslationServer.translate(str(jobs[0])), "icon": str(f[1]), 
			"jobs": jobs.map( func(j): return TranslationServer.translate(str(j))), "lines": lines, "rules": rules})
	return out


static func _class_line(line: String) -> Dictionary:
	line = line.strip_edges().trim_prefix("•").strip_edges()
	var who: = ""
	var cut: = line.find(" — ")
	if cut > 0 and cut < 48:
		who = line.substr(0, cut)
		line = line.substr(cut + 3)
	var title: = ""
	var best: = -1
	for c in ["：", " :", ":"]:
		var i: = line.find(c)
		if i > 0 and (best < 0 or i < best):
			best = i
			title = c


	var lead: = line.substr(0, maxi(best, 0))
	if best > 0 and best <= 72 and not (lead.contains(". ") or lead.contains("。") or lead.contains(";") or lead.contains("；")):
		var head: = line.substr(0, best).strip_edges()
		line = line.substr(best + title.length()).strip_edges()
		title = head

		if line != "":
			line = line.left(1).to_upper() + line.substr(1)
	else:
		title = ""
	return {"who": who, "title": title, "text": line}





static func _classes() -> Array:
	return [
		["Swordsman / Knight / Lord Knight / Crusader / Paladin", "bowling_bash", [
			TranslationServer.translate("• Lord Knight — Ímpetu (montado en tu Peco Peco): +1 carga cada 0,5 s en movimiento y -1 quieto; cada golpe de Spiral Pierce también suma. Hasta 10: +6% de todo tu daño por carga y Charge Attack +20% más por carga."), 
			TranslationServer.translate("• Lord Knight — Con las 10 cargas de Ímpetu, cada 0,3 s sale solo un tajo de aura hacia delante (120% de tu ataque básico); cada tercero es una X de dos cortes al doble."), 
			TranslationServer.translate("• Lord Knight — Parrying (arma a dos manos): cada golpe parado es Filo, +2% de daño y -6% de daño recibido por carga (hasta 10, 6 s). Cada 4 paradas, Riposte: un barrido a tu alrededor que te cura un 2% de vida."), 
			TranslationServer.translate("• Paladin — Grand Cross, Holy Cross, Gospel, Provoke, Martyr's Reckoning y tus escudos crecen con tu vida máxima y +0,4% por punto de defensa (escudos +0,8%, y +3% por punto de defensa del propio escudo)."), 
			TranslationServer.translate("• Paladin — Escudo Sagrado: cada golpe bloqueado o devuelto es una carga (una cada 0,4 s); con 5 cae el Juicio: 800% de tu ataque básico, Sagrado, a 6 m; aturde 1,5 s a los comunes y te cura un 5% de vida."), 
			TranslationServer.translate("• Paladin — Lo que provocas recibe +25% de tu daño y el doble de lo que reflejas. Shield Boomerang abolla (hasta 5, 6 s) y Shield Chain va primero a los abollados: +20% por abolladura, gastándolas."), 
		]], 
		["Mage / Wizard / High Wizard / Sage / Professor", "storm_gust", [
			TranslationServer.translate("• Wizard y High Wizard — Combo elemental: fuego, agua, viento o tierra marcan 4 s; otro elemento encima reacciona (x2,1 del golpe): vapor, cadena de rayos, tormenta de fuego, lava, lodo (frena) o arena (ciega)."), 
			TranslationServer.translate("• Wizard y High Wizard — Resonancia: cada reacción sobre un monstruo suma +6% a las siguientes sobre él si llegan en 4 s: hasta +120%, y hasta +1200% en jefes y MVP. Soul Strike detona sola una marca."), 
			TranslationServer.translate("• Mystical Amplification: tus hechizos pegan x2 (Nv1) a x3,6 (Nv5), pero tu área no pasa de +200%; cada 1% de área por encima se vuelve +1% de daño de habilidades."), 
			TranslationServer.translate("• Lanzamiento múltiple: cada 100% de probabilidad de doble lanzamiento es una copia segura y lo que sobra, la chance de otra. Máximo 3 copias extra (Professor, 4). Toda clase gana 0,4% por punto de FUE o INT, hasta 25%."), 
			TranslationServer.translate("• Sage y Professor — Double Casting vale para todas sus habilidades (Professor, el doble) y su FUE o INT no tiene el tope del 25%. Hindsight lanza como mucho un hechizo cada 0,25 s."), 
			TranslationServer.translate("• Professor — Spider Web: los atrapados reciben x2 de fuego, agua, tierra y viento 6 s. Su Tierra sobre un petrificado pega x1,5 y +25% a los frenados. High Wizard: su Agua sobre un congelado, x1,75."), 
		]], 
		["Archer / Hunter / Sniper", "falcon_assault", [
			TranslationServer.translate("• Hunter y Sniper — Blitz Beat: el halcón se lanza como mucho cada 0,35 s; las tiradas de en medio se guardan (hasta 16) y cada una suma una picada entera a la siguiente."), 
			TranslationServer.translate("• Hunter y Sniper — El halcón y las trampas no crecen con el Nv base sino con su nivel de habilidad pasado el máximo: Blitz Beat +60% por nivel, trampas +75%, Falcon Assault EX +100%."), 
			TranslationServer.translate("• Hunter y Sniper — Marca del cazador: una picada del halcón o una trampa marca 4 s, y tus flechas (ataque básico y habilidades de flecha) le pegan +40%."), 
			TranslationServer.translate("• Trampas: hasta 14 en el suelo, 20 s cada una (una nueva reemplaza a la más vieja). Sharp Shooting hace estallar al doble las trampas que cruza y pega x2 a jefes y MVP; Falcon Assault EX, x1,5."), 
			TranslationServer.translate("• Double Strafe EX, Arrow Shower EX y Charge Arrow EX crecen +100% de daño por nivel pasado el máximo (el resto de habilidades, +10%)."), 
			TranslationServer.translate("• Sniper — Con Steel Crow, cada golpe del halcón es Presa (+12% de todo tu daño a ese monstruo, hasta 10). Con Trap Research, minas y Sandman se rearman una vez y tu halcón detona tus trampas al doble."), 
		]], 
		["Bard / Dancer / Clown / Gypsy", "musical_strike", [
			TranslationServer.translate("• Motor del oficio: todo tu daño (habilidades y ataque básico) x1,6. Tus canciones o danzas suenan todas a la vez mientras hay pelea cerca y alcanzan al grupo a 6 m."), 
			TranslationServer.translate("• Bis: las canciones laten cada 0,5 s y cada 4.º compás es el Bis: durante él todo tu daño x2,5, las canciones dan el doble, Dissonance y Scream golpean otra vez y Musical Strike lanza otra andanada."), 
			TranslationServer.translate("• Dissonance y Scream: +40% por cada otra canción o danza sonando. Arrow Vulcan: +25% por cada canción o danza sonando."), 
			TranslationServer.translate("• Notas: Musical Strike deja notas en lo que golpea (hasta 5, 6 s); Dissonance, Scream y Arrow Vulcan le pegan +25% por nota. Musical Strike pega +30% por cada canción o danza sonando."), 
			TranslationServer.translate("• Dissonance EX: en cada Bis saca una carta del Tarot y la juega sobre lo que hay a 6 m. Cada carta tiene su atributo: cuanto más alto lo tengas frente al mayor de los tuyos, más sale (hasta x3)."), 
			TranslationServer.translate("• Cartas del Tarot: El Colgado (INT): congela 2,5 s. La Torre (DES): x5 del golpe sobre el más fuerte y a 2,6 m de él. La Templanza (AGI): medio golpe y confusión 4 s, sus golpes fallan."), 
			TranslationServer.translate("• Más cartas del Tarot: El Diablo (FUE): x2 del golpe y reciben +30% de daño de todos durante 6 s. El Sol (SUE): +40% de daño al grupo cercano 6 s. La Rueda de la Fortuna (SUE): dos cartas más."), 
			TranslationServer.translate("• Conjuntos (en grupo): un Bard o Clown con canciones y una Dancer o Gypsy con danzas a menos de 7 m tocan solos, por turnos, conjuntos de 10 s con 3 s entre uno y otro, para el grupo dentro de su círculo de 6 m."), 
			TranslationServer.translate("• Los cuatro conjuntos: Eternal Chaos: lo de dentro pierde defensa y resistencias y recibe +40% del grupo; el Aguante del MVP se llena x2. Ring of Nibelungen: habilidades x1,5. Drum on the Battlefield: +25% de daño, +10 de defensa y +0,4 s por muerte dentro (hasta +8 s). Invulnerable Siegfried: mecánicas del MVP a la mitad y te salva una vez de caer."), 
		]], 
		["Merchant / Blacksmith / Whitesmith", "cart_termination", [
			TranslationServer.translate("• Toda la línea del Merchant (también Alchemist y Creator): +12% de daño por cada x10 de zeny guardado fuera de la partida, desde 10.000 z (hasta +40%)."), 
			TranslationServer.translate("• Mammonite y Cart Termination gastan zeny de la partida; sin bastante, al 85%. Cart Termination +100% cada 4.000 z de la partida (hasta +200%). Mammonite EX: x1,5 con 100.000 z guardados y x2 con 1 millón (máx. x3)."), 
			TranslationServer.translate("• Blacksmith y Whitesmith — Motor de la forja: tus habilidades y tu ataque básico pegan x2, un jefe aturdido (Hammer Fall rompe su Aguante) recibe x5, y tus habilidades de carro y Mammonite +30% por nivel de calor."), 
			TranslationServer.translate("• Forja: cada golpe calienta el arma; llena, +1 de refino en la partida (hasta +15; Whitesmith +20), y cada refino da +3% de daño de habilidades. Pasado el límite seguro puede estallar alrededor y templarla 20 s."), 
			TranslationServer.translate("• Maximum Power-Thrust (Over Thrust EX, con 3 o más niveles de calor): vacía la forja y te da +12,5% de todo tu daño por nivel vaciado (hasta x2) durante 15 s; mientras, el arma se rompe la mitad."), 
			TranslationServer.translate("• Whitesmith — Fortuna: todo tu daño crece con el zeny guardado fuera de la partida: x2,5 con 10 millones, x4 con 100 millones y x5,5 con 1.000 millones (el tope)."), 
		]], 
		["Alchemist / Creator", "call_homunculus", [
			TranslationServer.translate("• Homúnculos: uno a tu lado; el Creator lleva dos, y uno más con Call Homunculus EX, el Embryo o el Pacto de la Manada. Pegan con el ATK de tu arma y tu INT, tu crítico y el daño de invocaciones."), 
			TranslationServer.translate("• Auras: Lif +15% de curación y cura al aliado más herido; Amistr +3 de defensa y +8% de vida; Filir +12% de velocidad de ataque y +8% de ataque básico; Vanilmirth +10% de área y +8% de daño de habilidades."), 
			TranslationServer.translate("• Call Homunculus EX (forma S): un Homúnculo más, todos pegan x1,3 (+15% por cada otro Homúnculo fuera), auras x1,5 y cada uno lanza su especial cada 7 s."), 
			TranslationServer.translate("• Invocaciones (Homúnculos y plantas): +50% de daño a jefes y élites, y tu velocidad de ataque por encima del tope también les suma daño. Cada mordisco de planta salta a otro monstruo a 4 m (60%)."), 
			TranslationServer.translate("• Acid Demonstration EX: el monstruo dentro recibe x1,20 de daño de todo y cada golpe de la zona le suma un 4%, hasta x1,40 (x1,60 jefes y MVP)."), 
			TranslationServer.translate("• Como toda la línea del Merchant: +12% de daño por cada x10 de zeny guardado fuera de la partida, desde 10.000 z (hasta +40%)."), 
		]], 
		["Thief / Assassin / Assassin Cross / Rogue / Stalker", "back_stab", [
			TranslationServer.translate("• Rogue y Stalker — Plagiarism: derrotar a un jefe o MVP copia para siempre la habilidad que representa (míralo en el Álbum). Después cualquier clase puede llevar una copia de ataque y una de apoyo."), 
			TranslationServer.translate("• Stalker — Botín: cada monstruo que desarma Full Strip y cada puñalada de Back Stab es una carga, +4% de todo tu daño (hasta 8), venenos incluidos; se pierden 8 s después de la última."), 
			TranslationServer.translate("• Back Stab EX: cada salto x1,45 de daño, +10% de crítico y x1,12 de daño crítico, hasta el 8.º salto. Sin espalda nueva, repite sobre el mismo al 60%. +1 salto por proyectil extra (hasta +4)."), 
			TranslationServer.translate("• Intimidate: lo que apuñala Back Stab recibe más daño de tus habilidades durante 6 s (en el Stalker, también de tus venenos y sangrados)."), 
			TranslationServer.translate("• Assassin Cross — Soul Destroyer: cada monstruo que matas a 9 m y cada hoja sobre un jefe te dan un alma; con 5, el siguiente lanzamiento las libera: una hoja más por alma al 50%. Crece con FUE e INT."), 
		]], 
		["Acolyte / Priest / High Priest / Monk / Champion", "heal", [
			TranslationServer.translate("• Judgment of Asgard: tu daño Sagrado deja marcas de Juicio (como mucho 2 por segundo): +3% de daño Sagrado recibido por marca; se borran tras 6 s sin luz. Signum Crucis: los no-muertos y demonios, el doble."), 
			TranslationServer.translate("• Priest y High Priest — Aspersio: lo que mata tu ataque básico estalla en luz y salta a otros monstruos al 70% (hasta 6 estallidos por segundo). Con Lex Aeterna, cada 4 golpes básicos marcan al monstruo."), 
			TranslationServer.translate("• Apoyo en grupo: tus bufos llegan a los aliados a 10 m y tus curas y barreras van al más herido a 7 m."), 
			TranslationServer.translate("• Monk y Champion — Esferas: una cada 14 golpes que das (7 en Critical Explosion), como mucho una cada 0,35 s, hasta 5. Cada una da +2% de velocidad de ataque y daño al ataque básico."), 
			TranslationServer.translate("• Asura Strike gasta las esferas: x0,25 sin ninguna y +0,15 por esfera (x1 con 5). Asura Strike EX crece además con tu vida máxima y barrera: x3,7 con 2.500, x18,5 con 40.000, x98 con 500.000."), 
			TranslationServer.translate("• Combo del Monk (ataque básico): cada golpe del combo es una carga (hasta 30, se pierden tras 2,5 s), +4% al combo. Chain Crush Combo (Champion) sale con 12 cargas y gasta la mitad: +8% de daño por carga."), 
		]], 
		["Taekwon Kid / Taekwon Girl / Star Gladiator / Soul Linker", "union", [
			TranslationServer.translate("• Posturas: cada golpe básico puede ponerte en una postura y su patada sale sola 0,16 s después (luego descansa 0,15 s)."), 
			TranslationServer.translate("• Counter Kick — Paradas: paras golpes y a quien se te acerca (cada monstruo cada 2 s, una parada cada 0,5 s) con la probabilidad de la postura, hasta 75% (mecánicas de MVP, la mitad), y contraatacas (como mucho cada 0,5 s)."), 
			TranslationServer.translate("• Counter Kick — Ki: cada parada +5% a su patada, hasta 10; se pierde tras 8 s sin parar. La 10.ª parada es un Contraataque perfecto: x2,5 (con el +50% del Ki) a todo a 4,5 m. Roundhouse Kick: el siguiente golpe en 1,5 s se para seguro."), 
			TranslationServer.translate("• Taekwon Mission: cada patada de postura (y cada hechizo de Soul Linker) suma racha, hasta 20 (30 con los Puños y como Soul Linker); se pierde tras 6 s sin sumar. Contra jefes y MVP vale el doble."), 
			TranslationServer.translate("• Star Gladiator — Union of the Sun, Moon and Stars: +35% de velocidad de ataque, +30% de daño, +15% de crítico y de velocidad, y cada golpe sale con patada; te cuesta un 1,2% de vida máxima por segundo."), 
			TranslationServer.translate("• Soul Linker — Motor del oficio: los golpes de tus espíritus (Estin, Esma, Eswoo, Ka-Kaite, Kaite Wave y lo que lanza Soul Link) pegan x2,4, y Resonancia: +20% cada golpe, hasta 20 (x5), se pierde en 2 s."), 
			TranslationServer.translate("• Soul Linker — Estin, Esma y Eswoo en ese orden en 3 s lanzan Ka-Kaite (x1,2 de los tres juntos). Kaite traga disparos (1 carga) y mecánicas de MVP (2, y se rompe); con 5 cargas, Kaite Wave."), 
			TranslationServer.translate("• Soul Linker — Cada Soul Link es un Vínculo para la partida: +3% de daño (hasta 10), también para los aliados que alcanza. Kaahi te cura al recibir golpes (una vez por segundo) y los golpes de espíritu curan un poco."), 
		]], 
		["Gunslinger / Rebellion", "desperado", [
			TranslationServer.translate("• Coin Flip: cada monstruo que matas da un 25% de moneda y cada crítico un 8%; cada golpe recibido te quita una. Cada moneda: +2% de daño y +1% de crítico (hasta 4 monedas, 10 en Nv5)."), 
			TranslationServer.translate("• Mira carmesí: lo que golpean Tracking, Desperado, Spread Attack, Fire Rain, Banishing Buster y Hammer of God queda marcado 6 s (hasta 30 monstruos)."), 
			TranslationServer.translate("• Dragon Tail: al lanzar una de esas habilidades estallan los marcados: 40% de su daño alrededor de cada uno, de Fuego (como mucho cada 0,6 s). Un jefe o MVP junta 5 miras y estalla con las 5, al 200% cada una."), 
			TranslationServer.translate("• Heat Barrel: quieto y disparando 0,35 s, el cañón se calienta del todo en 2,5 s, hasta el doble del bono de la habilidad. Al moverte deja de calentarse y se enfría poco a poco (15 s de lleno a frío)."), 
		]], 
		["Ninja / Kagerou / Oboro", "kunai_explosion", [
			TranslationServer.translate("• Throw Shuriken EX: cada golpe seguido sobre el mismo monstruo pega +4%, hasta 20 golpes (x1,76); cambiar de blanco empieza de nuevo."), 
			TranslationServer.translate("• Kagerou y Oboro — Kunai clavados: cada golpe de tus habilidades de lanzar clava un kunai (hasta 6, duran 6 s desde el último); Kunai Explosion los detona todos con el elemento de tu kunai."), 
			TranslationServer.translate("• Kagerou y Oboro — Sellos de ninjutsu: cada ninjutsu te da un sello de su elemento (hasta 3; 5 con Mirror Image EX), +10% de daño de ninjutsu cada uno. Con fuego, agua y viento a la vez, Sello triple: estallan solos."), 
			TranslationServer.translate("• Kagerou y Oboro — Cada sello da un 15% (hasta 75%) de que una sombra de Mirror Image lance también el ninjutsu desde donde está, al 50% de su daño."), 
			TranslationServer.translate("• Mirror Image: cada sombra recibe por ti un golpe de hasta el 25% de tu vida máxima; uno mayor la rompe y te llega la mitad. Con el EX, cada sombra repite tus ataques básicos al 20%."), 
			TranslationServer.translate("• Cicada Skin Shed: esquivas del todo un golpe, incluso los peligros del Infierno: uno cada 12 s en Nv1 y cada 5 s en Nv5."), 
		]], 
		["Summoner / Spirit Handler", "arclouse_dash", [
			TranslationServer.translate("• Tus animales pegan como habilidades de INT y crecen con el daño de invocaciones. Pickies y Tarous atacan más rápido con tu velocidad de ataque; hasta 14 de cada tipo (uno nuevo reemplaza al más viejo)."), 
			TranslationServer.translate("• Invocaciones: +50% de daño a jefes y élites, y tu velocidad de ataque por encima del tope también les suma daño."), 
			TranslationServer.translate("• Arclouse Dash pega más fuerte y corre más con tu velocidad de movimiento (hasta x3). Arrastra hasta 10 monstruos (no jefes) al final de la carga, donde chocan: 100% del golpe a su alrededor."), 
			TranslationServer.translate("• Lunatic Carrot Beat: hasta 6 zanahorias de cada lanzamiento se quedan en el suelo y estallan 0,9 s después por el 120% de una zanahoria."), 
			TranslationServer.translate("• Spirit of Sea: tus curas y barreras estallan en una ola de Agua que daña a los monstruos alrededor (3,2 m)."), 
		]], 
		["Druid / Karnos", "werewolf", [
			TranslationServer.translate("• Karnos — Ciclo salvaje: cada habilidad de Druid distinta lanzada en los últimos 5 s (menos una) multiplica el daño de todas x2,25, hasta 5 veces. Sus habilidades crecen además con su Nv base."), 
			TranslationServer.translate("• Karnos — El rayo carga su viento: con 6 cargas, los 3 siguientes hechizos de viento pegan x2. Earth Bud: 8 de Crecimiento hacen florecer Ground Bloom a tu alrededor (daña y cura)."), 
			TranslationServer.translate("• Marca de presa (Alpha Claw: cada 3.er lanzamiento de No Mercy Claw EX, x3): +30% de daño recibido de todos durante 6 s; si muere un marcado, tus habilidades de lobo recuperan un 15% de su recarga."), 
			TranslationServer.translate("• Karnos — Iron Howling (lobo): cada zarpazo es Furia (hasta 10, se pierde en 2 s); llena, cada zarpazo golpea a otro monstruo. Wind Veil (rapaz): cada pluma es Viento; lleno, cada 6 plumas salen 3 más (60%)."), 
			TranslationServer.translate("• Karnos — Bestia primigenia (con el Instinto de tu forma): cada 12 habilidades de tu forma, 8 s gigante: x2 de daño, recargas al doble y área x1,3."), 
			TranslationServer.translate("• Karnos — Armonía de los elementos (con Nature Logic): hielo, viento y tierra en 5 s desatan la Tormenta primigenia 6 s: cada 0,5 s un golpe de 10 veces el golpe medio de esos tres hechizos."), 
		]], 
		["Super Novice", "first_aid", [
			TranslationServer.translate("• Como mucho 2 habilidades de tu set pueden multiplicar tu daño (un % de daño, golpes dobles, daño crítico, Signum Crucis, Meltdown, Provoke...); las que pasen de 2 se quitan del set."), 
			TranslationServer.translate("• Tu set trae lo que necesitan sus habilidades: el carcaj (flechas, balas o kunai: un solo tipo de munición por set) y el carro del Merchant."), 
			TranslationServer.translate("• Desde tu primer Nivel de Renacimiento eliges la regla de otra clase entre 9: Kagerou, Sniper, Paladin, High Priest, Champion, Star Gladiator, Creator, Druid o High Wizard."), 
		]], 
	]
