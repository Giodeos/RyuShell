for (const o of workspace.screens) {
  const a = workspace.clientArea(KWin.MaximizeArea, o, workspace.currentDesktop);
  const g = o.geometry;
  print("RYU_AREA " + o.name + " " + (a.x - g.x) + " " + (a.y - g.y) + " " + a.width + " " + a.height);
}
