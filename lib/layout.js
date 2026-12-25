// Builds the Avela panels. Run by install.sh through plasmashell; the old layout is backed up first.
panels().forEach(p => p.remove())

const top_ = new Panel
top_.location = "top"; top_.height = 36; top_.lengthMode = "fill"; top_.floating = true; top_.hiding = "none"
top_.addWidget("avela.launcher")
top_.addWidget("avela.desktops")
top_.addWidget("avela.windowtitle")
top_.addWidget("org.kde.plasma.panelspacer")
const clock = top_.addWidget("org.kde.plasma.digitalclock")
clock.currentConfigGroup = ["Appearance"]
for (const [key, value] of [["showDate", true], ["dateDisplayFormat", 1], ["dateFormat", "custom"], ["customDateFormat", "ddd d. MMM  ·"], ["autoFontAndSize", false], ["boldText", true], ["fontWeight", 600], ["fontSize", 11]]) clock.writeConfig(key, value)
top_.addWidget("org.kde.plasma.panelspacer")
top_.addWidget("avela.load")
const tray = top_.addWidget("org.kde.plasma.systemtray")
tray.currentConfigGroup = ["General"]      // these are in the control panel
tray.writeConfig("hiddenItems", ["org.kde.plasma.networkmanagement", "org.kde.plasma.bluetooth", "org.kde.plasma.volume", "org.kde.plasma.brightness", "org.kde.plasma.mediacontroller"])
top_.addWidget("avela.controlpanel")

const dock = new Panel
dock.location = "bottom"; dock.height = 52; dock.alignment = "center"; dock.lengthMode = "fit"; dock.floating = true; dock.hiding = "none"
dock.addWidget("avela.launchpad")
const tasks = dock.addWidget("org.kde.plasma.icontasks")
tasks.currentConfigGroup = ["General"]
tasks.writeConfig("launchers", ["applications:org.kde.dolphin.desktop", "applications:org.kde.konsole.desktop", "preferred://browser", "applications:org.kde.discover.desktop", "applications:avela-settings.desktop"])
dock.addWidget("avela.trash")
