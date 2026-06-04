import QtQuick 2.15
import QtQuick.Window 2.15
pragma Singleton

QtObject {
    // set up JetBrains
    // ---------------------
    // Mutable properties
    // ---------------------

    id: global

    property int currentSessionIndex: sessionModel.lastIndex

    // ---------------------
    // Immutable properties
    // ---------------------
    readonly property real scaleFactor: Math.max(0.5, Math.min(screenWidth / 1920, screenHeight / 1080))
    readonly property real fontS: 14 * scaleFactor
    readonly property real fontM: 16 * scaleFactor
    readonly property real fontL: 18 * scaleFactor
    readonly property real fontXL: 22 * scaleFactor
    readonly property real fontXXL: 24 * scaleFactor
    readonly property real screenWidth: Screen.width
    readonly property real screenHeight: Screen.height
    readonly property string defaultBackground: "Assets/background.png"
    readonly property string defaultAvatar: "Assets/logo.svg"
    readonly property FontLoader
    nerd: FontLoader {
        source: "Assets/nerd-font.ttf"
    }

    readonly property string stateDir: config.stateDir || ""

    readonly property var overrideConfig: parseStateConfig()

    function readFile(path) {
        if (!path) return "";
        var xhr = new XMLHttpRequest();
        xhr.open("GET", "file://" + path, false);
        try {
            xhr.send();
            if (xhr.status === 200 || xhr.status === 0)
                return xhr.responseText;
        } catch (e) {}
        return "";
    }

    function parseConfig(text) {
        var result = {};
        var lines = text.split('\n');
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim();
            if (line && !line.startsWith('#') && !line.startsWith('[')) {
                var eq = line.indexOf('=');
                if (eq > 0)
                    result[line.substring(0, eq).trim()] = line.substring(eq + 1).trim();
            }
        }
        return result;
    }

    function parseStateConfig() {
        if (!stateDir) return {};
        var text = readFile(stateDir + "/theme.conf");
        return text ? parseConfig(text) : {};
    }

    function cfg(key, fallback) {
        if (overrideConfig.hasOwnProperty(key))
            return overrideConfig[key];
        return config[key] || fallback;
    }

    readonly property string nerdFont: nerd.status === FontLoader.Ready ? nerd.name : "monospace"
    readonly property string font: cfg("fontFamily", "Fira Sans, Noto Sans, sans-serif")
    readonly property int backgroundBlur: parseInt(cfg("blurRadius", "0"))
    readonly property real cardOpacity: parseFloat(cfg("cardOpacity", "0"))
    readonly property real cardBorderRadius: parseFloat(cfg("cardRadius", "20")) * scaleFactor
    readonly property real buttonBorderRadius: parseFloat(cfg("borderRadius", "20")) * scaleFactor
    readonly property real inputBorderRadius: parseFloat(cfg("passwordInputRadius", "20")) * scaleFactor
    readonly property bool dropShadows: cfg("dropShadows", "false") === "true"
    // Colors
    readonly property color mPrimary: cfg("mPrimary", "#fff59b")
    readonly property color mOnPrimary: cfg("mOnPrimary", "#0e0e43")
    readonly property color mSecondary: cfg("mSecondary", "#a9aefe")
    readonly property color mOnSecondary: cfg("mOnSecondary", "#0e0e43")
    readonly property color mTertiary: cfg("mTertiary", "#9BFECE")
    readonly property color mOnTertiary: cfg("mOnTertiary", "#0e0e43")
    readonly property color mError: cfg("mError", "#FD4663")
    readonly property color mOnError: cfg("mOnError", "#0e0e43")
    readonly property color mSurface: cfg("mSurface", "#070722")
    readonly property color mOnSurface: cfg("mOnSurface", "#f3edf7")
    readonly property color mSurfaceVariant: cfg("mSurfaceVariant", "#11112d")
    readonly property color mOnSurfaceVariant: cfg("mOnSurfaceVariant", "#7c80b4")
    readonly property color mOutline: cfg("mOutline", "#21215F")
    readonly property color mShadow: cfg("mShadow", "#070722")
    readonly property color mHover: cfg("mHover", "#9BFECE")
    readonly property color mOnHover: cfg("mOnHover", "#0e0e43")
    readonly property bool isDarkMode: isDarkColor(mSurface)

    function isDarkColor(color) {
        var brightness = Math.sqrt(0.299 * Math.pow(color.r, 2) + 0.587 * Math.pow(color.g, 2) + 0.114 * (Math.pow(color.b, 2)));
        return brightness < 0.5;
    }

    function getColorOffset(color) {
        if (isDarkMode)
            return Qt.lighter(color, 1.7);
        else
            return Qt.darker(color, 1.2);
    }

}
