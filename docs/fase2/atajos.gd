extends SceneTree
## Herramienta de revisión del claudquitecto, no del juego. ¿Se pasa cada reto del N1 sin la habilidad que pide?
## Para usarla: copiarla a la raíz de una copia del repo y lanzar un proceso por caso, de 0 a 15 (unos minutos cada uno):
##   godot --headless --path . -s atajos.gd -- 0
## Solo hace falta repetirla si cambia el mapa o un número de movimiento. Las columnas son las de niveles/N1.txt.
const H := 4
func filas() -> Array:
	var t := FileAccess.get_file_as_string("res://niveles/N1.txt").replace("\r","").split("mapa:\n")[1]
	return Array(t.strip_edges().split("\n"))
func poner(f: Array, x0: int, x1: int, y0: int, y1: int, l: String) -> void:
	for y in range(y0, y1+1): f[y] = f[y].substr(0,x0-1)+l.repeat(x1-x0+1)+f[y].substr(x1)
# a,b: columnas del recorte; ini columna/fila del aire; meta columna minima y fila maxima de pies
func busca(nombre: String, f: Array, heroe: int, a: int, b: int, ic: int, ir: int, mc: int, mr: int) -> void:
	var g: Array[String] = []
	for y in f.size():
		var s := ""
		for x in range(a,b+1):
			var l: String = f[y][x-1]
			if x==ic and y==ir: l="R"
			elif l in "TG": l="#"
			elif not l in "#~%.": l="."
			s+=l
		g.append(s)
	var m := Mapa.desde_texto("nombre: x\nmapa:\n"+"\n".join(g))
	if not m.errores.is_empty(): print(nombre," ERROR ",m.errores); return
	var p := load("res://mundo/parametros.tres") as Parametros
	var s := Partida.new(m,p)
	s.heroe=heroe
	var cola := [[s.pos,s.vel,true,false,false,s._coyote,0,false]]
	var vistos := {}
	var i := 0
	var t0 := Time.get_ticks_msec()
	var maxc := 0.0; var miny := 999.0
	while i < cola.size():
		var e: Array = cola[i]; cola[i]=null; i+=1
		for acc in 6:
			s.pos=e[0]; s.vel=e[1]; s.en_suelo=e[2]; s.segundo_gastado=e[3]; s._salto_cortable=e[4]
			s._coyote=e[5]; s._buffer=e[6]; s._saltar_antes=e[7]; s.quemandose=0; s.corazones=3; s.invulnerable=0
			var en := Entrada.de(acc%3-1, acc>=3)
			for k in H:
				s.paso(en)
				if s.quemandose>0: break
			if s.quemandose>0: continue
			var c: float = s.pos.x/16+a
			if s.en_suelo:
				maxc=maxf(maxc,c); miny=minf(miny,s.pos.y/16)
				if c>=mc and s.pos.y/16<=mr:
					print("%s: LLEGA (%d estados, %d pasos)" % [nombre,vistos.size(),i]); return
			var k2 := hash([roundi(s.pos.x/4),roundi(s.pos.y/4),roundi(s.vel.x/40),roundi(s.vel.y/30),s.en_suelo,s.segundo_gastado,s._salto_cortable,s._coyote>0,s._saltar_antes])
			if vistos.has(k2): continue
			vistos[k2]=true
			cola.append([s.pos,s.vel,s.en_suelo,s.segundo_gastado,s._salto_cortable,s._coyote,s._buffer,s._saltar_antes])
		if Time.get_ticks_msec()-t0>480000: print(nombre,": SIN ACABAR col ",maxc," fila ",miny," estados ",vistos.size()); return
	print("%s: no llega. Agotado: %d estados, col max %.1f, fila de pies min %.1f" % [nombre,vistos.size(),maxc,miny])
func _init() -> void:
	var n := int(OS.get_cmdline_user_args()[0])
	var f := filas()
	var R := 0; var J := 1
	match n:
		0:
			busca("R3 Josem",f,J,60,112,62,15,101,12); busca("R3 Rebeca",f,R,60,112,62,15,101,12)
		1:
			busca("R4 sin carga (Rebeca)",f,R,100,165,103,11,153,99)
		2:
			busca("Hoyo R5 Josem",f,J,155,222,160,15,193,16); busca("Rio R5 Josem desde la orilla",f,J,155,222,196,15,212,16)
		3:
			busca("Rio R5 Rebeca",f,R,155,222,160,15,212,16); busca("Cosa 2 Rebeca",f,R,155,222,160,15,171,8); busca("Cosa 2 Josem",f,J,155,222,160,15,166,12)
		4:
			busca("R6 sin tarta, muestra entera, Rebeca",f,R,212,274,219,15,248,12)
		5:
			poner(f,231,232,13,15,"."); poner(f,231,232,15,15,"#")
			busca("R6 sin tarta, muestra caida, Rebeca",f,R,212,274,219,15,248,12)
		6:
			poner(f,248,251,10,13,"."); poner(f,248,251,14,15,"#")
			busca("R6 tarta caida, Rebeca",f,R,212,274,219,15,252,10); busca("R6 tarta caida, Josem",f,J,212,274,219,15,252,10)
		7,8,9,10:
			var k := n-7
			poner(f,298,300,14,16,"."); poner(f,298+4*k,300+4*k,14,16,"#")
			poner(f,275,276,14,15,"#") # muestra en el tunel
			busca("R7 %d empujones, Rebeca"%k,f,R,274,345,278,15,313,10)
			if k==3: busca("R7 3 empujones, Josem",f,J,274,345,278,15,313,10)
		11:
			poner(f,275,276,14,15,"."); poner(f,284,285,14,15,"#")
			busca("R7 galleta de muestra en su tope, sin empujar la otra, Rebeca",f,R,274,345,278,15,313,10)
		12:
			busca("Cosa 3: subir a la caja, Rebeca",f,R,310,345,314,9,319,6); busca("Cosa 3 Josem",f,J,310,345,314,9,319,6)
		13:
			busca("R8 rio 1 Josem",f,J,330,418,336,15,363,16); busca("R8 rio 1 Rebeca",f,R,330,418,336,15,363,16)
		14:
			busca("R8 muro sin carga",f,R,330,418,364,15,384,99); busca("R8 rio 2 Rebeca",f,R,384,418,386,15,402,16); busca("R8 rio 2 Josem",f,J,384,418,386,15,402,16)
		15:
			busca("Salir del hoyo R5 Josem, hacia la izquierda no medido; R1 Josem",f,J,1,60,4,15,57,16)
	quit()
