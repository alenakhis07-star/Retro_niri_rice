import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#111214"

    // Палитра Retro Minimal Dark
    readonly property color cBg:      "#111214"
    readonly property color cBg2:     "#181a1d"
    readonly property color cBar:     "#1a1c20"
    readonly property color cFg:      "#dcd8cc"
    readonly property color cHi:      "#d6d2c4"
    readonly property color cDim:     "#7c7f87"
    readonly property color cLine:    "#3e414a"
    readonly property color cBorder:  "#8c8a82"
    readonly property color cRed:     "#c94c5b"
    readonly property color cAmber:   "#d4a24c"
    readonly property color cTeal:    "#5ea8a7"
    readonly property string fontFam: config.Font || "Terminus (TTF)"
    readonly property int fontSz:     parseInt(config.FontSize) || 15

    property string errorMsg: ""

    function currentSessionName() {
        return sessionBox.currentText !== "" ? sessionBox.currentText : "default";
    }

    function nextSession() {
        if (sessionBox.count > 0) {
            sessionBox.currentIndex = (sessionBox.currentIndex + 1) % sessionBox.count;
        }
    }

    function doLogin() {
        errorMsg = "";
        sddm.login(userInput.text, passInput.text, sessionBox.currentIndex);
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            errorMsg = "неверный пароль";
            passInput.text = "";
            passInput.forceActiveFocus();
        }
        function onLoginSucceeded() {
            errorMsg = "";
        }
    }

    // Тёмный 1-bit дизер-фон
    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.Background || "background.png"
        fillMode: Image.PreserveAspectCrop
        smooth: false
    }

    // Лёгкое затемнение для читаемости
    Rectangle {
        anchors.fill: parent
        color: "#22000000"
    }

    // Верхняя полоска в стиле Waybar (тонкая 1px рамка, 0px углы)
    Rectangle {
        id: topBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 8
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        height: 32
        color: cBg
        border.width: 2
        border.color: "#8c8a82"
        radius: 0
        clip: true

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 12

            Text {
                text: "::"
                color: cHi
                font.family: fontFam
                font.pixelSize: fontSz
                font.bold: true
            }

            Rectangle { width: 1; height: 18; color: cLine }

            Text {
                text: sddm.hostName || "cachyos"
                color: cDim
                font.family: fontFam
                font.pixelSize: fontSz
            }

            Rectangle { width: 1; height: 18; color: cLine }

            // Переключатель сеанса в верхнем баре
            MouseArea {
                id: barSessionArea
                implicitWidth: barSessionText.implicitWidth + 12
                implicitHeight: 24
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: nextSession()

                Rectangle {
                    anchors.fill: parent
                    color: barSessionArea.containsMouse ? cHi : "transparent"
                    Text {
                        id: barSessionText
                        anchors.centerIn: parent
                        text: "session: " + currentSessionName()
                        color: barSessionArea.containsMouse ? cBg : cFg
                        font.family: fontFam
                        font.pixelSize: fontSz
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // Индикатор раскладки клавиатуры (кликабельный, без квадратика — как в Waybar)
            MouseArea {
                id: layoutArea
                visible: keyboard && keyboard.layouts && keyboard.layouts.length > 0
                implicitWidth: layoutLabel.implicitWidth + 10
                implicitHeight: 24
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (keyboard && keyboard.layouts.length > 0) {
                        keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length;
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: layoutArea.containsMouse ? cHi : "transparent"
                    Text {
                        id: layoutLabel
                        anchors.centerIn: parent
                        text: {
                            if (keyboard && keyboard.layouts && keyboard.layouts.length > 0) {
                                var l = keyboard.layouts[keyboard.currentLayout];
                                return l && l.shortName ? l.shortName.toUpperCase() : "EN";
                            }
                            return "EN";
                        }
                        color: layoutArea.containsMouse ? cBg : cHi
                        font.family: fontFam
                        font.pixelSize: fontSz
                        font.bold: true
                    }
                }
            }

            Rectangle { width: 1; height: 18; color: cLine }

            // Дата через точку и время
            Text {
                id: clockText
                color: cHi
                font.family: fontFam
                font.pixelSize: fontSz
                font.bold: true
                text: Qt.formatDateTime(new Date(), config.DateFormat || "dd.MM.yyyy HH:mm")

                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: clockText.text = Qt.formatDateTime(new Date(), config.DateFormat || "dd.MM.yyyy HH:mm")
                }
            }

            Rectangle { width: 1; height: 18; color: cLine }

            // Кнопки питания
            Row {
                spacing: 4
                Repeater {
                    model: [
                        { label: "sleep",    action: "suspend",  danger: false },
                        { label: "reboot",   action: "reboot",   danger: false },
                        { label: "poweroff", action: "poweroff", danger: true  }
                    ]
                    delegate: MouseArea {
                        id: pwrBtn
                        implicitWidth: pwrLbl.implicitWidth + 10
                        implicitHeight: 24
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (modelData.action === "suspend") sddm.suspend();
                            else if (modelData.action === "reboot") sddm.reboot();
                            else if (modelData.action === "poweroff") sddm.powerOff();
                        }

                        Rectangle {
                            anchors.fill: parent
                            color: pwrBtn.containsMouse ? (modelData.danger ? cRed : cHi) : "transparent"
                            Text {
                                id: pwrLbl
                                anchors.centerIn: parent
                                text: modelData.label
                                color: pwrBtn.containsMouse ? cBg : cDim
                                font.family: fontFam
                                font.pixelSize: fontSz
                                font.bold: pwrBtn.containsMouse
                            }
                        }
                    }
                }
            }
        }
    }

    // Жёсткая тонкая 2px тень под окном входа
    Rectangle {
        x: loginWindow.x + 3
        y: loginWindow.y + 3
        width: loginWindow.width
        height: loginWindow.height
        color: "#aa050507"
    }

    // Центральное ретро-окно входа (вдохновлено классическим окном входа в тёмном минимализме)
    Rectangle {
        id: loginWindow
        anchors.centerIn: parent
        width: 520
        height: 214
        color: cBg
        border.width: 2
        border.color: "#b5b2a6"
        radius: 0

        // Заголовок окна (строгий ретро-тайтлбар)
        Rectangle {
            id: titleBar
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            height: 26
            color: cBar

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: config.HeaderText || "System Login"
                color: cHi
                font.family: fontFam
                font.pixelSize: fontSz
                font.bold: true
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "[tty]"
                color: cDim
                font.family: fontFam
                font.pixelSize: fontSz - 1
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: cLine
            }
        }

        // Тело окна: слева поля ввода, справа 3 кнопки (OK / Clear / session)
        RowLayout {
            anchors.top: titleBar.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 16
            spacing: 16

            // Левая колонка: подсказка + поля логина и пароля
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Text {
                    text: config.PromptText || "Введите имя пользователя и пароль для входа."
                    color: cDim
                    font.family: fontFam
                    font.pixelSize: fontSz - 1
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                // Поле User
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "User:"
                        color: cFg
                        font.family: fontFam
                        font.pixelSize: fontSz
                        Layout.preferredWidth: 78
                    }

                    QQC2.TextField {
                        id: userInput
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        text: userModel.lastUser || ""
                        color: cFg
                        selectionColor: cHi
                        selectedTextColor: cBg
                        font.family: fontFam
                        font.pixelSize: fontSz
                        leftPadding: 8
                        rightPadding: 8
                        verticalAlignment: TextInput.AlignVCenter
                        background: Rectangle {
                            color: cBg2
                            border.width: 1
                            border.color: userInput.activeFocus ? cBorder : cLine
                            radius: 0
                        }
                        KeyNavigation.tab: passInput
                        onAccepted: passInput.forceActiveFocus()
                    }
                }

                // Поле Password
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "Password:"
                        color: cFg
                        font.family: fontFam
                        font.pixelSize: fontSz
                        Layout.preferredWidth: 78
                    }

                    QQC2.TextField {
                        id: passInput
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        echoMode: TextInput.Password
                        passwordCharacter: "*"
                        color: cFg
                        selectionColor: cHi
                        selectedTextColor: cBg
                        font.family: fontFam
                        font.pixelSize: fontSz
                        leftPadding: 8
                        rightPadding: 8
                        verticalAlignment: TextInput.AlignVCenter
                        background: Rectangle {
                            color: cBg2
                            border.width: 1
                            border.color: passInput.activeFocus ? cBorder : cLine
                            radius: 0
                        }
                        KeyNavigation.tab: userInput
                        onAccepted: doLogin()
                    }
                }

                // Статус ошибки / Caps Lock
                Text {
                    Layout.fillWidth: true
                    font.family: fontFam
                    font.pixelSize: fontSz - 1
                    color: errorMsg !== "" ? cRed : cAmber
                    text: {
                        if (errorMsg !== "") return "! " + errorMsg;
                        if (keyboard && keyboard.capsLock) return "! включён Caps Lock";
                        return " ";
                    }
                }
            }

            // Правая колонка: кнопки OK, Clear и переключатель сеанса (как в референсе #5!)
            ColumnLayout {
                Layout.preferredWidth: 102
                Layout.alignment: Qt.AlignTop
                Layout.topMargin: 24
                spacing: 8

                // Кнопка OK (инвертированная)
                MouseArea {
                    id: okBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 30
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: doLogin()

                    Rectangle {
                        anchors.fill: parent
                        color: okBtn.containsMouse ? cFg : cHi
                        border.width: 1
                        border.color: cHi
                        radius: 0
                        Text {
                            anchors.centerIn: parent
                            text: "OK"
                            color: cBg
                            font.family: fontFam
                            font.pixelSize: fontSz
                            font.bold: true
                        }
                    }
                }

                // Кнопка Clear
                MouseArea {
                    id: clearBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 30
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        passInput.text = "";
                        errorMsg = "";
                        passInput.forceActiveFocus();
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: clearBtn.containsMouse ? cBar : cBg2
                        border.width: 1
                        border.color: clearBtn.containsMouse ? cBorder : cLine
                        radius: 0
                        Text {
                            anchors.centerIn: parent
                            text: "Clear"
                            color: cFg
                            font.family: fontFam
                            font.pixelSize: fontSz
                        }
                    }
                }

                // Выбор сеанса (все установленные DE/WM из sessionModel)
                QQC2.ComboBox {
                    id: sessionBox
                    Layout.fillWidth: true
                    Layout.preferredHeight: 30
                    model: sessionModel
                    textRole: "name"
                    currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
                    hoverEnabled: true

                    contentItem: Text {
                        leftPadding: 6
                        rightPadding: 18
                        text: sessionBox.displayText
                        color: cTeal
                        font.family: fontFam
                        font.pixelSize: fontSz - 1
                        font.bold: true
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }

                    indicator: Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: "v"
                        color: cDim
                        font.family: fontFam
                        font.pixelSize: fontSz - 2
                    }

                    background: Rectangle {
                        color: sessionBox.hovered || sessionBox.popup.visible ? cBar : cBg2
                        border.width: 1
                        border.color: sessionBox.hovered || sessionBox.popup.visible ? cTeal : cLine
                        radius: 0
                    }

                    delegate: QQC2.ItemDelegate {
                        id: sessionItem
                        width: sessionBox.popup.width
                        height: 28
                        highlighted: sessionBox.highlightedIndex === index
                        contentItem: Text {
                            text: model.name
                            color: sessionItem.highlighted ? cBg : cFg
                            font.family: fontFam
                            font.pixelSize: fontSz - 1
                            font.bold: sessionItem.highlighted
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }
                        background: Rectangle {
                            color: sessionItem.highlighted ? cHi : cBg
                            radius: 0
                        }
                    }

                    popup: QQC2.Popup {
                        y: sessionBox.height + 2
                        width: Math.max(sessionBox.width, 200)
                        implicitHeight: contentItem.implicitHeight + 4
                        padding: 2

                        contentItem: ListView {
                            clip: true
                            implicitHeight: contentHeight
                            model: sessionBox.popup.visible ? sessionBox.delegateModel : null
                            currentIndex: sessionBox.highlightedIndex
                        }

                        background: Rectangle {
                            color: cBg
                            border.width: 2
                            border.color: "#b5b2a6"
                            radius: 0
                        }
                    }
                }
            }
        }
    }

    // Горячие клавиши: F1 — сменить сеанс
    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_F1) {
            nextSession();
            event.accepted = true;
        }
    }

    Component.onCompleted: {
        if (userInput.text.length > 0) {
            passInput.forceActiveFocus();
        } else {
            userInput.forceActiveFocus();
        }
    }
}
