# Historia #7c: buscar y filtrar el catálogo (temporal; se elimina al aprobarla en /pareja)

Estado: **aprobada**, con las sugerencias incluidas.

## Historia
Como usuario final, quiero buscar y filtrar el catálogo (Todos, Equipos, Material, y por área y categoría), para encontrar rápido lo que necesito. (RF-38.4) Requiere: 7b

## Criterios de aceptación
- [ ] Dado que estoy en el catálogo, cuando escribo en "Buscar recursos", entonces mientras escribo quedan solo los recursos cuyo nombre o características contienen el texto.
- [ ] Dado que estoy en el catálogo, cuando toco "Todos", "Equipos" o "Material", o elijo un área o una categoría con el botón de filtros, entonces veo los recursos que cumplen a la vez todo lo activo y el texto buscado, sin perder lo que ya había elegido.
- [ ] Dado que ningún recurso cumple, cuando se aplica la búsqueda o el filtro, entonces veo "No encontramos recursos con esos filtros".

## Plan
- El catálogo gana el buscador, los tres botones ("Todos" activo al entrar) y el botón de filtros, que abre un panel para elegir un área y una categoría.
- Estado: combina texto, tipo, área y categoría sobre el catálogo ya cargado; lo elegido no depende de lo que se esté mostrando.
- Un recurso por cantidad aparece al filtrar por un área si esa área tiene unidades, y sigue mostrando el total de todas.
- Datos y API: no hay peticiones nuevas; las áreas y categorías del panel salen del mismo catálogo.

## Fuera de alcance
- Botón "Espacios": se quita porque el catálogo no muestra espacios (diferencia con el diseño).
- Elegir de qué área sale un recurso (#8: el reparto es automático).
- Elegir varias áreas o categorías a la vez.
- "Recursos destacados" y "Ver todo".
- Recordar los filtros para la siguiente solicitud.

## Dependencias del backend
- Ningún endpoint nuevo.
- La agrupación por nombre de la 7b debe entregar **en qué áreas** hay unidades de cada recurso, no solo la suma.

## Incluido en la historia (eran sugerencias)
- La búsqueda no distingue mayúsculas ni acentos ("camara" encuentra "Cámara").
- El botón de filtros se marca cuando hay uno activo y se ofrece "Limpiar filtros".
- La búsqueda también encuentra por número de inventario.
