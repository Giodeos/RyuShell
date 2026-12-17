// Ryu: recuerda el orden en que se minimizan las ventanas
var pila = [];

function quitar(w) {
    var i = pila.indexOf(w);
    if (i >= 0) pila.splice(i, 1);
}

function vigilar(w) {
    if (!w || (!w.normalWindow && !w.dialog)) return;
    if (w.minimized) pila.push(w);
    w.minimizedChanged.connect(function () {
        quitar(w);
        if (w.minimized) pila.push(w);
    });
}

workspace.windowList().forEach(vigilar);
workspace.windowAdded.connect(vigilar);
workspace.windowRemoved.connect(quitar);

registerShortcut("RyuRestaurarMinimizada",
                 "Ryu: restaurar la ultima ventana minimizada", "",
                 function () {
    var w = pila.pop();
    if (!w) return;
    w.minimized = false;
    workspace.activeWindow = w;
});
