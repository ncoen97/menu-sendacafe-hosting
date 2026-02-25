# menu-sendacafe-hosting

Mini proyecto para publicar un link corto en Firebase Hosting que redirige (HTTP `302`) al PDF del menu en Google Drive.

## Objetivo

- URL publica para QR: `https://menu-sendacafe.web.app/`
- Respuesta en `/`: redirect `302` al PDF de Drive
- Mantenimiento barato y simple: actualizar el mismo archivo en Drive para conservar el mismo `FILE_ID`

## Requisitos

- Node.js 18+
- npm 10+
- Cuenta Google con acceso a Firebase y Drive

## Estructura

- `firebase.json`: reglas de hosting, redirect y headers de seguridad
- `.firebaserc`: proyecto Firebase por defecto
- `public/404.html`: pagina 404 minima
- `scripts/set-drive-id.sh`: actualiza el `FILE_ID` de Drive en `firebase.json`
- `scripts/check.sh`: valida `302` y `404` en el sitio desplegado

## Setup inicial

1. Instalar dependencias locales:
   ```bash
   npm install
   ```
2. Login en Firebase:
   ```bash
   npm run login
   ```
3. Crear proyecto Firebase en Console con ID `menu-sendacafe` (sin Analytics).
   - Si no esta disponible: `menu-senda-cafe`, `menu-sendacafe-ar`, `menu-sendacafe-qr`
4. Ajustar `.firebaserc` si el ID final no es `menu-sendacafe`.
5. Preparar Drive:
   - Subir PDF del menu
   - Compartir como `Anyone with the link` + `Viewer`
   - Copiar `FILE_ID`
6. Configurar destino de redirect:
   ```bash
   npm run set:drive-id -- <FILE_ID_o_URL_de_Drive>
   ```
7. Deploy:
   ```bash
   npm run deploy
   ```
8. Verificacion:
   ```bash
   npm run check
   ```

## Operacion diaria

- Cambio normal del menu:
  - Reemplazar/actualizar el mismo archivo en Drive (mismo `FILE_ID`)
  - No hace falta redeploy
- Cambio excepcional de archivo nuevo:
  ```bash
  npm run set:drive-id -- <NUEVO_FILE_ID_o_URL>
  npm run deploy
  npm run check
  ```

## Seguridad y costo

- Sin backend, sin base de datos, sin secretos en repo.
- Hosting estatico con redirect, dentro del tier gratis (Spark) para uso normal de menu QR.
- Headers globales:
  - `Cache-Control: no-store`
  - `X-Content-Type-Options: nosniff`
  - `Referrer-Policy: no-referrer`
