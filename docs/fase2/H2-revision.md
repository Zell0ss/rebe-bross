# H2: el nivel 1 jugable — revisión

Responde a: 9915f6f (H2-informe)

## 1. Resultado: **aprobado. Ya puede jugar Josem.** H2 se cierra cuando diga que el nivel le gusta

## 2. Qué he comprobado

En una copia limpia del repo:
- **Pruebas:** 104 de 104. Las normas, los textos y el guion son copias idénticas.
- **El bot:** `fin=true cosas=3`, con la misma grabación que hay en el repo.
- **Retoque de Brote:** hecho en `Partida`, también en `copia()`.
- **Escena:** leída entera. No repite reglas de `nucleo/`. La cámara enseña la cosa 2, las frases esperan a que se suelte B y las tildes se ven.
- **Capturas:** vistas la de carteles, R6, R7, cosa 2, Brote y el final. Cada pieza se distingue.
- **Paquete:** el `.pck` de `export/nivel1/` arranca desde una carpeta vacía y lleva los textos. Los sonidos pasan `--comprobar`.
- **Sin comprobar:** los sonidos de oído, el mando, la consola y si divierte.

## 3. Hallazgos

| # | Qué | De quién es |
|---|---|---|
| 1 | Carteles, banco y Brote se dibujan delante del héroe: al pasar por un cartel, le tapa la cara | Programador, menor |

**Desviaciones:** las dos, bien. Que Select no reinicie en el nivel evita perder la partida por error.

**Con qué se prueba la consola:** primero la prueba técnica de siempre y después `export/nivel1/`, que exige más que el gimnasio y lo incluye todo.

## Para el programador

Responde a: 9915f6f (H2-informe)

1. **Retoque, cuando Josem no esté jugando:** carteles, banco, cosas y Brote, detrás del héroe. La tarta y la galleta se quedan como están. El caramelo tiene que seguir tapando al héroe al hundirse. Vuelve a exportar. Basta un commit.
2. **Después, espera.** Lo siguiente es lo que diga Josem al jugar, que se apunta en `docs/diseno/niveles/N1.md`, `## Resultados de jugarlo`. Si cambia el mapa, lo cambia el claudesigner y tú repites el bot.
3. Los sprites tendrán su propio plan cuando Josem apruebe el nivel.

---

# Cierre, 2026-12-14

Responde a: e08d6ad (H2-informe, anexo)

Josem da por bueno el nivel para ponerle los gráficos: sin atascos, de 3 a 5 minutos y sin cambios en el mapa. El retoque del orden de dibujo (65b7e83), visto en el código y bien. **H2 y la fase 2 están cerrados.**

## Para el programador

Responde a: e08d6ad (H2-informe, anexo)

Sigue en `docs/fase3/PLAN.md`, cuando Josem lo apruebe.
