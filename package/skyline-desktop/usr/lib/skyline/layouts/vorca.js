// VorcaOS layout: one flat black bar at the bottom, edge to edge.
// Start, search and Task View on the left, then your apps, the tray, the clock and Show Desktop.
var old = panels();
for (var i = 0; i < old.length; i++) {
    old[i].remove();
}

var panel = new Panel("org.kde.panel");
panel.location = "bottom";
panel.height = 2 * Math.ceil(gridUnit * 2.3 / 2);
panel.lengthMode = "fill";
panel.floating = false;

panel.addWidget("org.skyline.vorcastart");

var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", "preferred://filemanager,preferred://browser,applications:skyline-settings.desktop");

panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("org.kde.plasma.digitalclock");
panel.addWidget("org.kde.plasma.showdesktop");
