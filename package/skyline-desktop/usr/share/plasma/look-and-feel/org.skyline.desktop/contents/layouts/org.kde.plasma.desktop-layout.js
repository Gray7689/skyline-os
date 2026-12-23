// VorcaOS first-login desktop: the same bar as usr/lib/skyline/layouts/vorca.js, plus the black wallpaper.
var desktopsArray = desktopsForActivity(currentActivity());
for (var j = 0; j < desktopsArray.length; j++) {
    var d = desktopsArray[j];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/SkyLine-Vorca/contents/images/3840x2160.png");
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
