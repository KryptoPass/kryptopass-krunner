# KryptoPass para KRunner

Busca en la bóveda y copia desde KRunner escribiendo `kp`. Habla con KryptoPass
solo por D-Bus (`org.kryptopass.Vault`): la app aprueba y hace cada copia, y
ningún secreto pasa por este proceso.

```sh
just build
just install        # en ~/.local
```

- Necesita `kryptopass-core` como checkout hermano (`../kryptopass-core`).
- Se instala en el **mismo prefijo que KryptoPass**: la app solo confía en el
  `kryptopass-krunner` que está junto a su propio binario, y muestra su página de
  ajustes solo si lo encuentra.
- Los ajustes se editan en KryptoPass. El formato del archivo compartido es de la
  crate `kp-krunner-settings`, en Core.
- `KP_KRUNNER_CALLERS` cambia los programas permitidos por defecto. Se lee al
  compilar, así que hay que usar el mismo valor en la app y aquí.
