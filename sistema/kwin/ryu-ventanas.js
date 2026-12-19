function instantanea(quitar) {
  const lista = [];
  const actual = workspace.currentDesktop.x11DesktopNumber;
  for (const w of workspace.windowList()) {
    if (!w.normalWindow || w.resourceClass == "quickshell") continue;
    if (quitar && w.internalId.toString() == quitar.internalId.toString()) continue;
    const o = w.output.geometry;
    const g = w.frameGeometry;
    lista.push({
      id: w.internalId.toString(),
      titulo: w.caption,
      app: w.resourceClass,
      df: w.desktopFileName,
      min: w.minimized,
      act: w.active,
      cur: actual,
      esc: w.desktops.length > 0 ? w.desktops[0].x11DesktopNumber : 0,
      x: g.x - o.x,
      y: g.y - o.y,
      an: g.width,
      al: g.height,
      pan: o.width,
      pal: o.height
    });
  }
  print("RYU_VENTANAS " + JSON.stringify(lista));
}

instantanea(null);

function avisar() { instantanea(null); }

function conectar(w) {
  if (!w.normalWindow) return;
  w.minimizedChanged.connect(avisar);
  w.captionChanged.connect(avisar);
  w.desktopsChanged.connect(avisar);
  w.windowClassChanged.connect(avisar);
}

for (const w of workspace.windowList()) conectar(w);
workspace.windowAdded.connect(function (w) { conectar(w); instantanea(null); });
workspace.windowRemoved.connect(function (w) { instantanea(w); });
workspace.windowActivated.connect(avisar);
workspace.currentDesktopChanged.connect(avisar);
