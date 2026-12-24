// Copia el bot (el mismo de la consola) dentro de la app y le aplica el parche de compatibilidad con WhatsApp Web
const fs = require("fs"), path = require("path"), { execFileSync } = require("child_process");
const ORIG = path.join(__dirname, "..", "..", "bot"), DEST = path.join(__dirname, "..", "bot");
fs.rmSync(DEST, { recursive: true, force: true });
const CON_BOT = /const CON_BOT = true;/.test(fs.readFileSync(path.join(__dirname, "..", "main.js"), "utf8"));
if (CON_BOT) fs.mkdirSync(path.join(DEST, "imagenes-para-enviar"), { recursive: true });
if (CON_BOT) for (const f of ["bot.js", "anuncios.js", "imagenes.js", "logo.png", "mana.css", "config.ejemplo.json"]) fs.copyFileSync(path.join(ORIG, f), path.join(DEST, f));
if (CON_BOT) for (const f of fs.readdirSync(path.join(ORIG, "imagenes-para-enviar"))) if (/\.(png|jpe?g|webp)$/i.test(f)) fs.copyFileSync(path.join(ORIG, "imagenes-para-enviar", f), path.join(DEST, "imagenes-para-enviar", f));
fs.copyFileSync(path.join(ORIG, "logo.png"), path.join(__dirname, "..", "ui", "logo.png"));
// Panel del organizador: la página completa de la liga (la pública en Netlify queda solo para jugadores)
const WEB = path.join(__dirname, "..", "..", "web"), WDEST = path.join(__dirname, "..", "web");
fs.rmSync(WDEST, { recursive: true, force: true }); fs.mkdirSync(WDEST, { recursive: true });
for (const f of ["index.html", "conexion.js", "config.js", "logo.png", "logo-256.png", "favicon.png", "apple-touch-icon.png", "privacidad.html"]) if (fs.existsSync(path.join(WEB, f))) fs.copyFileSync(path.join(WEB, f), path.join(WDEST, f));
// Imágenes de los sobres (premios)
if (fs.existsSync(path.join(WEB, "sobres"))) fs.cpSync(path.join(WEB, "sobres"), path.join(WDEST, "sobres"), { recursive: true });
{ const f = path.join(WDEST, "index.html"); let h = fs.readFileSync(f, "utf8");
  h = h.replace('<a class="btn ghost" id="lnkOther" href="jugador.html">Portal de jugadores</a>', '<a class="btn ghost" id="lnkOther" href="https://liga-eldesafio.netlify.app/" target="_blank" rel="noopener">Página de jugadores</a>')
       .replace('const other = $("lnkOther"); if (other) other.href = other.getAttribute("href").split("?")[0] + "?liga=" + LIGA + (TEST ? "&test=1" : "");', 'const other = $("lnkOther"); if (other) other.href = "https://liga-eldesafio.netlify.app/?liga=" + LIGA + (TEST ? "&test=1" : "");');
  fs.writeFileSync(f, h); }
if (CON_BOT) try { execFileSync(process.execPath, [path.join(DEST, "bot.js"), "--solo-parche"], { stdio: "inherit", env: Object.assign({}, process.env, { BOT_DATOS: DEST }) }); } catch (e) { console.log("Aviso: no se pudo aplicar el parche ahora (se aplica al abrir la app)."); }
// whatsapp-web.js 1.34.8 + arreglo "Socket" (upstream 38eb45b, aún no publicado en npm): WhatsApp Web ya no carga
// WAWebSocketModel en la pantalla de QR y la librería se caía con "Cannot read properties of null (reading 'Socket')".
{ const pk = path.join(__dirname, "..", "node_modules", "whatsapp-web.js", "package.json");
  if (CON_BOT && fs.existsSync(pk) && JSON.parse(fs.readFileSync(pk, "utf8")).version === "1.34.8") {
    fs.copyFileSync(path.join(__dirname, "..", "parches", "wwebjs-1.34.8-Client.js"), path.join(path.dirname(pk), "src", "Client.js"));
    console.log("Arreglo Socket de whatsapp-web.js aplicado."); } }
console.log(CON_BOT ? "Bot copiado en la app." : "App sin bot: panel de la liga y pantalla de la TV.");
