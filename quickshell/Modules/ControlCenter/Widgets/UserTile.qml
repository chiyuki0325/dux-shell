import QtQuick
import qs.Common
import qs.Modules.ControlCenter
import qs.Modules.DDash
import qs.Services
import qs.Widgets
import "../utils/widgets.js" as WidgetUtils

Item {
    id: root

    property var widgetData: ({})
    property var widgetDef: null
    property var host: null
    property bool live: true
    property bool interactive: true
    property real columns: 2
    property real rows: 2
    property bool compact: false
    property bool small: false

    signal optionChanged(string key, var value)

    readonly property real bodyInset: small ? Math.max(0, (height - CcMetrics.smallRowHeight) / 2) : 0
    readonly property real bodyHeight: Math.max(0, height - bodyInset * 2)
    readonly property bool wide: width >= bodyHeight * 2
    readonly property bool background: widgetData?.background === true
    readonly property bool tall: height >= CcMetrics.gridRowUnit * 2
    readonly property real inset: background ? (tall ? CcMetrics.tallTilePadding : small ? CcMetrics.smallTilePadding : CcMetrics.tilePadding) : 0
    readonly property real avatarSide: Math.min(width, bodyHeight) - inset * 2
    readonly property string shape: widgetData?.shape ?? WidgetUtils.USER_SHAPES[0]
    readonly property bool tapToClose: interactive && (host?.tapToClose ?? false)
    readonly property real bodyRadius: {
        if (!background)
            return Theme.fullRadius(avatarSide, avatarSide);
        return CcMetrics.tileRadius(width, height, bodyHeight);
    }

    width: parent?.width ?? 0
    height: parent?.height ?? 0
    LayoutMirroring.enabled: I18n.isRtl
    LayoutMirroring.childrenInherit: true
    Accessible.role: Accessible.StaticText
    Accessible.name: UserInfoService.fullName || UserInfoService.username

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        y: root.bodyInset
        height: root.bodyHeight
        radius: root.bodyRadius
        color: CcMetrics.tileInactiveColor
        border.width: Theme.layerOutlineWidth
        border.color: Theme.outlineMedium
        visible: root.background
    }

    UserIdentity {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.inset
        anchors.rightMargin: root.inset
        y: root.bodyInset + root.inset
        height: Math.max(0, root.bodyHeight - root.inset * 2)
        live: root.live
        narrow: !root.wide
        shape: root.shape
        options: DashRegistry.resolvedOptions("user", root.widgetData)
        avatarSize: height
        fontScale: CcMetrics.fontScale
        textGap: Theme.spacingM
        stacked: root.rows >= 2
        contentColor: Theme.onSurface
        mutedColor: Theme.onSurfaceVariant
    }

    StyledButton {
        objectName: "userCloseButton"
        anchors.left: parent.left
        anchors.right: parent.right
        y: root.bodyInset
        height: root.bodyHeight
        visible: root.tapToClose
        radius: root.bodyRadius
        Accessible.name: I18n.tr("Close")
        onClicked: root.host?.closeRequested()

        FocusRing {
            visible: parent.visualFocus
        }

        StateLayer {
            control: parent
            cornerRadius: root.bodyRadius
        }
    }

    StyledButton {
        objectName: "userAvatarButton"
        x: !root.wide ? (root.width - width) / 2 : I18n.isRtl ? root.width - root.inset - width : root.inset
        y: root.bodyInset + (root.bodyHeight - height) / 2
        width: root.avatarSide
        height: root.avatarSide
        radius: Theme.fullRadius(width, height)
        visible: root.interactive
        Accessible.name: I18n.tr("Users & accounts", "settings sidebar category")
        onClicked: root.host?.accountsRequested()

        FocusRing {
            visible: parent.visualFocus
        }

        StateLayer {
            control: parent
            cornerRadius: parent.radius
            tooltipText: parent.Accessible.name
        }
    }
}
