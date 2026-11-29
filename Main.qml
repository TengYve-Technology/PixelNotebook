import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts

Window {
    id: mainWindow
    width: 250
    height: 250
    visible: true
    title: "Pixel Notebook"
    color: "#000000" 
    flags: Qt.Window | Qt.FramelessWindowHint 
    
    onWidthChanged: { if (width !== height) height = width }
    onHeightChanged: { if (height !== width) height = height }

    // 默认字体
    property string uiFont: "fusion pixel 12px prop zh-hans, Courier New"
    property string editorZhFont: "MiSans, Microsoft YaHei"
    property string editorEnFont: "Cascadia Mono, Consolas"
    
    property bool isZh: true 
    property bool isEditing: false 
    property bool isBackgroundMode: false 
    
    property string currentNoteText: ""
    property string savedNoteText: ""
    property string currentFileName: ""
    property string currentNoteTitle: ""
    
    property var openedNotes: []
    property int currentTabIndex: -1
    
    property int focusIndex: 0
    property var currentMenuItems: []
    
    property string currentPathZh: "主界面"
    property string currentPathEn: "ROOT"
    
    property bool isNamingMode: false
    property bool isFontEditingMode: false
    property string fontEditingAction: "" 
    
    // 弹窗与确认状态
    property bool isDeleteConfirm: false
    property string deleteTargetFileName: ""
    property bool isCloseConfirm: false
    property string closeTargetFileName: ""

    property string tempNewFileName: ""
    property bool showTutorial: false
    property string combinedEditorFont: editorZhFont + ", " + editorEnFont
    property bool hasUnsavedChanges: isEditing && (currentNoteText !== savedNoteText)

    // 自动保存
    property string autoSaveMode: "blur" 
    property int autoSaveCharLimit: 50
    property int charsSinceLastSave: 0

    // 滤镜
    property bool enableScanlines: false

    // ==========================================
    // 全局键盘
    // ==========================================
    Item {
        id: globalKeyHandler
        anchors.fill: parent
        focus: true
        z: 999
        
        Component.onCompleted: globalKeyHandler.forceActiveFocus()

        Keys.onPressed: (event) => {
            if (isDeleteConfirm) {
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    noteManager.deleteNote(deleteTargetFileName)
                    isDeleteConfirm = false
                    if (currentFileName === deleteTargetFileName) { 
                        isEditing = false
                        currentPathZh = "管理便签"
                        currentPathEn = "MANAGE"
                    }
                    refreshMenu()
                    event.accepted = true
                } else if (event.key === Qt.Key_Escape) {
                    isDeleteConfirm = false
                    event.accepted = true
                }
                return
            }

            if (isCloseConfirm) {
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    forceCloseNote(closeTargetFileName)
                    isCloseConfirm = false
                    event.accepted = true
                } else if (event.key === Qt.Key_Escape) {
                    isCloseConfirm = false
                    event.accepted = true
                }
                return
            }

            if (showTutorial) {
                if (event.key === Qt.Key_Escape || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    showTutorial = false
                    saveConfig()
                    event.accepted = true
                }
                return
            }

            if (event.key === Qt.Key_Tab && event.modifiers === Qt.ControlModifier) {
                if (isEditing) exitEditing()
                isBackgroundMode = !isBackgroundMode
                event.accepted = true
                return
            }

            if (isEditing && !isBackgroundMode) {
                if (event.key === Qt.Key_Escape) {
                    exitEditing()
                    event.accepted = true
                }
                return
            }

            if (!isBackgroundMode) {
                if (event.key === Qt.Key_Up && focusIndex > 0) focusIndex--
                else if (event.key === Qt.Key_Down && focusIndex < currentMenuItems.length - 1) focusIndex++
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Right) enterCurrentItem(currentMenuItems[focusIndex])
                else if (event.key === Qt.Key_Escape || event.key === Qt.Key_Left) {
                    if (currentPathZh === "字体设置" || currentPathZh === "自动保存设置" || currentPathZh === "显示设置") { 
                        currentPathZh = "设置"
                        currentPathEn = "SETTINGS"
                        refreshMenu() 
                    } else if (currentPathZh !== "主界面") { 
                        currentPathZh = "主界面"
                        currentPathEn = "ROOT"
                        refreshMenu() 
                    }
                } else if (currentPathZh === "管理便签" && (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace)) {
                    let item = currentMenuItems[focusIndex]
                    if (item && item.action === "file") {
                        deleteTargetFileName = item.fileName
                        isDeleteConfirm = true
                    }
                }
                event.accepted = true
            } else if (isBackgroundMode) {
                if (event.key === Qt.Key_Escape) isBackgroundMode = false
                else if (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) {
                    if (backStackView.currentIndex > 0) {
                        requestCloseNote(openedNotes[backStackView.currentIndex - 1].fileName)
                    }
                } else if (event.key === Qt.Key_Return) {
                    if (backStackView.currentIndex === 0) { 
                        isBackgroundMode = false
                        refreshMenu() 
                    } else {
                        switchToTab(backStackView.currentIndex - 1)
                    }
                } else if (event.key === Qt.Key_Left && backStackView.currentIndex > 0) {
                    backStackView.currentIndex--
                } else if (event.key === Qt.Key_Right && backStackView.currentIndex < backStackView.count - 1) {
                    backStackView.currentIndex++
                }
                event.accepted = true
            }
        }
    }

    // 顶部状态栏
    Rectangle {
        id: topBar
        width: parent.width; height: 35
        color: "#111111"
        visible: !isBackgroundMode
        
        MouseArea {
            anchors.fill: parent
            property point clickPos: "0,0"
            onPressed: (mouse) => { clickPos = Qt.point(mouse.x, mouse.y) }
            onPositionChanged: (mouse) => {
                if (pressed) {
                    mainWindow.x += mouse.x - clickPos.x
                    mainWindow.y += mouse.y - clickPos.y
                }
            }
        }

        Rectangle {
            width: 26; height: 26
            anchors.left: parent.left; anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            color: backMa.containsMouse ? "#333333" : "transparent"
            
            Text {
                anchors.centerIn: parent
                text: "<"
                color: "#ffffff"
                font.family: uiFont
                font.pixelSize: 12
            }
            MouseArea {
                id: backMa
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (isEditing) { exitEditing() }
                    else if (isNamingMode) { isNamingMode = false; globalKeyHandler.forceActiveFocus() }
                    else if (isFontEditingMode) { isFontEditingMode = false; globalKeyHandler.forceActiveFocus() }
                    else if (currentPathZh === "字体设置" || currentPathZh === "自动保存设置" || currentPathZh === "显示设置") { 
                        currentPathZh = "设置"
                        currentPathEn = "SETTINGS"
                        refreshMenu() 
                    }
                    else if (currentPathZh !== "主界面") { 
                        currentPathZh = "主界面"
                        currentPathEn = "ROOT"
                        refreshMenu() 
                    }
                }
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 40
            anchors.verticalCenter: parent.verticalCenter
            text: isEditing ? currentNoteTitle : (isZh ? currentPathZh : currentPathEn)
            color: "#ffffff"
            font.family: uiFont
            font.pixelSize: 12
        }

        Rectangle {
            width: 28; height: 26
            anchors.right: parent.right; anchors.rightMargin: 38
            anchors.verticalCenter: parent.verticalCenter
            color: langMa.containsMouse ? "#333333" : "transparent"
            radius: 4
            
            Text {
                anchors.centerIn: parent
                text: isZh ? "EN" : "中"
                color: "#ffffff"
                font.family: uiFont
                font.pixelSize: 10
            }
            MouseArea {
                id: langMa
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    isZh = !isZh
                    saveConfig()
                }
            }
        }

        Rectangle {
            width: 26; height: 26
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            color: closeMa.containsMouse ? "#ff4444" : "transparent"
            
            Text {
                anchors.centerIn: parent
                text: "X"
                color: "#ffffff"
                font.family: uiFont
                font.pixelSize: 12
            }
            MouseArea {
                id: closeMa
                anchors.fill: parent
                hoverEnabled: true
                onClicked: Qt.quit()
            }
        }
    }

    // 前台主体
    Item {
        anchors.top: topBar.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        visible: !isBackgroundMode

        Loader {
            id: namingLoader
            anchors.fill: parent
            active: isNamingMode
            sourceComponent: Component {
                Item {
                    Column {
                        anchors.centerIn: parent
                        spacing: 15
                        Text { text: isZh ? "命名你的便签" : "Name your note"; color: "#ffffff"; font.family: uiFont }
                        Rectangle {
                            width: 180; height: 32; color: "#111111"; border.color: "#ffffff"
                            TextField {
                                id: nameField
                                anchors.fill: parent
                                text: currentNoteTitle
                                color: "#ffffff"
                                font.family: uiFont
                                horizontalAlignment: TextInput.AlignHCenter
                                background: null
                                selectByMouse: true
                                inputMethodHints: Qt.ImhNone
                                onTextChanged: currentNoteTitle = text
                                Component.onCompleted: forceActiveFocus()
                                onAccepted: {
                                    if (currentNoteTitle.trim() !== "") {
                                        noteManager.saveNote(tempNewFileName, "")
                                        openNote(tempNewFileName, currentNoteTitle)
                                    }
                                    isNamingMode = false
                                    globalKeyHandler.forceActiveFocus()
                                }
                            }
                        }
                    }
                }
            }
        }

        Loader {
            id: fontLoader
            anchors.fill: parent
            active: isFontEditingMode
            sourceComponent: Component {
                Item {
                    Column {
                        anchors.centerIn: parent
                        spacing: 15
                        Text { 
                            text: fontEditingAction === "ui" ? "UI 字体" : (fontEditingAction === "zh" ? "编辑器中文字体" : "编辑器英文字体")
                            color: "#ffffff"
                            font.family: uiFont 
                        }
                        Rectangle {
                            width: 210; height: 32; color: "#111111"; border.color: "#ffffff"
                            TextField {
                                id: fontField
                                anchors.fill: parent
                                text: {
                                    if (fontEditingAction === "ui") return uiFont
                                    if (fontEditingAction === "zh") return editorZhFont
                                    return editorEnFont
                                }
                                color: "#ffffff"
                                font.family: uiFont
                                horizontalAlignment: TextInput.AlignHCenter
                                background: null
                                selectByMouse: true
                                inputMethodHints: Qt.ImhNone
                                
                                onTextChanged: {
                                    if (fontEditingAction === "ui") uiFont = text
                                    else if (fontEditingAction === "zh") editorZhFont = text
                                    else if (fontEditingAction === "en") editorEnFont = text
                                }
                                Component.onCompleted: forceActiveFocus()
                                onAccepted: {
                                    saveConfig()
                                    isFontEditingMode = false
                                    globalKeyHandler.forceActiveFocus()
                                }
                            }
                        }
                    }
                }
            }
        }

        // 菜单
        Item {
            anchors.fill: parent
            visible: !isEditing && !isNamingMode && !isFontEditingMode

            Rectangle {
                width: parent.width - 30; height: 32
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height / 2 - height / 2; color: "#ffffff"
            }

            Item {
                id: menuContainer
                anchors.fill: parent; clip: true

                Column {
                    id: columnLayout
                    width: parent.width; spacing: 0
                    y: menuContainer.height / 2 - 16 - (focusIndex * 32)
                    Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                    Repeater {
                        model: currentMenuItems
                        delegate: Item {
                            width: columnLayout.width; height: 32
                            Text {
                                anchors.left: parent.left; anchors.leftMargin: 20
                                anchors.verticalCenter: parent.verticalCenter
                                text: (index === focusIndex ? "> " : "   ") + (isZh ? modelData.name_zh : modelData.name_en)
                                color: index === focusIndex ? "#000000" : "#666666"
                                font.family: uiFont
                                font.pixelSize: 12
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: { 
                                    focusIndex = index
                                    enterCurrentItem(modelData) 
                                }
                            }
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onWheel: (wheel) => {
                        if (wheel.angleDelta.y > 0 && focusIndex > 0) focusIndex--
                        else if (wheel.angleDelta.y < 0 && focusIndex < currentMenuItems.length - 1) focusIndex++
                    }
                }
            }

            Text {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottomMargin: 6
                text: isZh ? "按 [Delete] 删除" : "Press [Delete] to remove"
                color: "#555555"
                font.family: uiFont
                font.pixelSize: 8
                visible: currentPathZh === "管理便签"
            }
        }

        // 编辑器
        Loader {
            id: editorLoader
            anchors.fill: parent
            visible: isEditing
            active: isEditing 
            sourceComponent: editorComponent

            Component {
                id: editorComponent
                Item {
                    Flickable {
                        id: noteFlick
                        anchors.fill: parent
                        contentWidth: width
                        contentHeight: editLayout.height + 15
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        Behavior on contentY { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                        Row {
                            id: editLayout
                            width: parent.width

                            Column {
                                id: lineNumbers
                                width: 26
                                topPadding: 12
                                Repeater {
                                    model: noteEdit.lineCount
                                    delegate: Item {
                                        width: 26
                                        height: noteEdit.lineHeight
                                        Text {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 6
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: index + 1
                                            color: "#555555"
                                            font.family: uiFont
                                            font.pixelSize: 12
                                        }
                                    }
                                }
                            }

                            TextEdit {
                                id: noteEdit
                                width: noteFlick.width - 32
                                topPadding: 12
                                text: currentNoteText
                                color: "#ffffff"
                                font.family: combinedEditorFont
                                font.pixelSize: 13
                                wrapMode: TextEdit.Wrap
                                selectByMouse: true
                                property real lineHeight: 16
                                
                                onTextChanged: {
                                    currentNoteText = text
                                    if (autoSaveMode === "char") {
                                        if (text.length > savedNoteText.length) {
                                            charsSinceLastSave += (text.length - savedNoteText.length)
                                            if (charsSinceLastSave >= autoSaveCharLimit) {
                                                saveCurrentNote()
                                                charsSinceLastSave = 0
                                            }
                                        } else {
                                            charsSinceLastSave = 0
                                        }
                                    }
                                }
                                
                                Component.onCompleted: forceActiveFocus()
                                
                                cursorDelegate: Rectangle {
                                    width: 2
                                    height: 14
                                    color: "#ffffff"
                                    SequentialAnimation on opacity {
                                        loops: Animation.Infinite
                                        NumberAnimation { from: 1.0; to: 0.0; duration: 600; easing.type: Easing.InOutQuad }
                                        NumberAnimation { from: 0.0; to: 1.0; duration: 600; easing.type: Easing.InOutQuad }
                                    }
                                }

                                Keys.onPressed: (event) => {
                                    if (event.key === Qt.Key_S && event.modifiers === Qt.ControlModifier) {
                                        saveCurrentNote()
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Tab && event.modifiers === Qt.ControlModifier) {
                                        exitEditing()
                                        isBackgroundMode = true
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Escape) {
                                        exitEditing()
                                        event.accepted = true
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // 弹窗
    Item {
        anchors.fill: parent
        visible: isDeleteConfirm
        z: 9000
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.9 }
        Rectangle {
            width: 220; height: 120
            anchors.centerIn: parent
            color: "#111111"
            border.color: "#ff4444"
            border.width: 2
            Column {
                anchors.centerIn: parent
                spacing: 10
                Text { 
                    text: isZh ? "你的便签会永远消失！" : "Note will be gone forever!"
                    color: "#ff4444"; font.family: uiFont; font.pixelSize: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text { 
                    text: "[Enter] Y  [Esc] N"
                    color: "#888888"; font.family: uiFont; font.pixelSize: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }
    
    Item {
        anchors.fill: parent
        visible: isCloseConfirm
        z: 9000
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.9 }
        Rectangle {
            width: 220; height: 120
            anchors.centerIn: parent
            color: "#111111"
            border.color: "#ff4444"
            border.width: 2
            Column {
                anchors.centerIn: parent
                spacing: 10
                Text { 
                    text: isZh ? "放弃未保存的修改？" : "Discard unsaved changes?"
                    color: "#ff4444"; font.family: uiFont; font.pixelSize: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text { 
                    text: "[Enter] Y  [Esc] N"
                    color: "#888888"; font.family: uiFont; font.pixelSize: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }
    
    Item {
        anchors.fill: parent
        visible: showTutorial
        z: 9999
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.95 }
        Column {
            anchors.centerIn: parent
            spacing: 8
            Text { text: isZh ? "使用教程" : "Tutorial"; color: "#ffffff"; font.family: uiFont; font.pixelSize: 14 }
            Text { text: "- Ctrl+Tab：后台 / BG"; color: "#aaaaaa"; font.family: uiFont; font.pixelSize: 10 }
            Text { text: "- Ctrl+S：保存 / Save"; color: "#aaaaaa"; font.family: uiFont; font.pixelSize: 10 }
            Text { text: "- Esc：退出 / Exit"; color: "#aaaaaa"; font.family: uiFont; font.pixelSize: 10 }
            Text { text: isZh ? "按 Enter 关闭" : "Press Enter to close"; color: "#666666"; font.family: uiFont; font.pixelSize: 8; topPadding: 10 }
        }
        Rectangle {
            width: 60; height: 24
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 10
            color: skipMa.containsMouse ? "#ffffff" : "#222222"
            border.color: "#ffffff"
            border.width: 1
            Text { anchors.centerIn: parent; text: "SKIP"; color: skipMa.containsMouse ? "#000000" : "#ffffff"; font.family: uiFont; font.pixelSize: 10 }
            MouseArea { id: skipMa; anchors.fill: parent; hoverEnabled: true; onClicked: { showTutorial = false; saveConfig(); } }
        }
    }

    // 后台
    Item {
        anchors.fill: parent
        visible: true
        enabled: isBackgroundMode
        opacity: isBackgroundMode ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 350; easing.type: Easing.OutQuart } }
        
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.98 }
        
        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 5
            text: "<"
            color: "#444444"
            font.family: uiFont
            font.pixelSize: 18
            visible: backStackView.currentIndex > 0
        }
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: 5
            text: ">"
            color: "#444444"
            font.family: uiFont
            font.pixelSize: 18
            visible: backStackView.currentIndex < backStackView.count - 1
        }
        
        PathView {
            id: backStackView
            anchors.fill: parent
            model: [{ "name_zh": "主界面", "name_en": "ROOT", "isRoot": true, "cachedText": "" }].concat(openedNotes)
            interactive: false 
            preferredHighlightBegin: 0.5
            preferredHighlightEnd: 0.5
            highlightRangeMode: PathView.StrictlyEnforceRange
            
            path: Path {
                startX: width / 2
                startY: height / 2
                PathLine { x: width / 2 + 1; y: height / 2 + 1 }
            }
            delegate: Item {
                width: 180
                height: 180
                property bool isCurrent: PathView.isCurrentItem
                scale: isCurrent ? 1.0 : 0.75
                opacity: isCurrent ? 1.0 : 0.3
                z: isCurrent ? 100 : 1
                
                Behavior on scale { NumberAnimation { duration: 350; easing.type: Easing.OutQuart } }
                Behavior on opacity { NumberAnimation { duration: 350; easing.type: Easing.OutQuart } }
                
                Rectangle {
                    id: backCard
                    anchors.fill: parent
                    color: "#111111"
                    border.color: (isCurrent && hasUnsavedChanges && currentTabIndex === index - 1) ? "#ff4444" : (isCurrent ? "#ffffff" : "#222222")
                    border.width: 2
                    property real tiltX: 0
                    property real tiltY: 0
                    transform: [
                        Rotation { 
                            origin.x: width / 2
                            origin.y: height / 2
                            axis { x: 1; y: 0; z: 0 }
                            angle: backCard.tiltX 
                        },
                        Rotation { 
                            origin.x: width / 2
                            origin.y: height / 2
                            axis { x: 0; y: 1; z: 0 }
                            angle: backCard.tiltY 
                        }
                    ]
                    Text {
                        id: cardTitle
                        anchors.top: parent.top
                        anchors.topMargin: 8
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: isZh ? modelData.name_zh : modelData.name_en
                        color: (isCurrent && hasUnsavedChanges && currentTabIndex === index - 1) ? "#ff4444" : (isCurrent ? "#ffffff" : "#666666")
                        font.family: uiFont
                        font.pixelSize: 12
                    }
                    Text {
                        anchors.top: cardTitle.bottom
                        anchors.topMargin: 8
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 10
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 10
                        text: modelData.isRoot ? "" : modelData.cachedText
                        color: "#666666"
                        font.family: combinedEditorFont
                        font.pixelSize: 9
                        wrapMode: Text.Wrap
                        clip: true
                    }
                    
                    // --- 关闭按钮独立在最上层 ---
                    Rectangle {
                        width: 22
                        height: 22
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 6
                        color: cardCloseMa.containsMouse ? "#ff4444" : "#222222"
                        visible: isCurrent && !modelData.isRoot
                        z: 10 // 确保层级最高
                        
                        Text {
                            anchors.centerIn: parent
                            text: "X"
                            color: "#fff"
                            font.family: uiFont
                            font.pixelSize: 8
                        }
                        MouseArea {
                            id: cardCloseMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                // 强制关闭逻辑
                                requestCloseNote(modelData.fileName)
                            }
                        }
                    }

                    // --- 拖拽/倾斜区域被推到下面 ---
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: isCurrent
                        onPositionChanged: (mouse) => {
                            let nx = (mouse.x / width) * 2 - 1
                            let ny = (mouse.y / height) * 2 - 1
                            backCard.tiltY = nx * 10
                            backCard.tiltX = -ny * 10
                        }
                        onExited: { 
                            backCard.tiltX = 0
                            backCard.tiltY = 0 
                        }
                        onClicked: {
                            if (modelData.isRoot) { 
                                isBackgroundMode = false
                                refreshMenu() 
                            } else {
                                switchToTab(index - 1) 
                            }
                        }
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                onWheel: (wheel) => {
                    if (wheel.angleDelta.y > 0 && backStackView.currentIndex > 0) backStackView.currentIndex--
                    else if (wheel.angleDelta.y < 0 && backStackView.currentIndex < backStackView.count - 1) backStackView.currentIndex++
                }
            }
        }
    }

    // 底部条
    Rectangle {
        width: 60
        height: 3
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        visible: isEditing
        color: hasUnsavedChanges ? "#ff4444" : "#ffffff"
        Behavior on color { ColorAnimation { duration: 300 } }
        MouseArea {
            anchors.fill: parent
            onClicked: { if (hasUnsavedChanges) saveCurrentNote() }
        }
    }

    // 滤镜
    Item {
        anchors.fill: parent
        z: 99999
        visible: enableScanlines
        Repeater {
            model: 125
            Rectangle {
                y: index * 2
                width: parent.width
                height: 1
                color: "#000000"
                opacity: 0.15
            }
        }
    }

    // 核心逻辑
    function refreshMenu() {
        if (currentPathZh === "主界面") {
            currentMenuItems = [
                { "name_zh": "新建便签", "name_en": "NEW NOTE", "action": "new" },
                { "name_zh": "管理便签", "name_en": "MANAGE", "action": "open" },
                { "name_zh": "设置", "name_en": "SETTINGS", "action": "settings" },
                { "name_zh": "退出程序", "name_en": "QUIT", "action": "quit" }
            ]
        } else if (currentPathZh === "管理便签") {
            let files = noteManager.getNoteFiles()
            let list = []
            for (let i = 0; i < files.length; i++) {
                let displayName = files[i].replace(".txt", "")
                list.push({ "name_zh": displayName, "name_en": displayName, "action": "file", "fileName": files[i] })
            }
            if (list.length === 0) list.push({ "name_zh": "(空)", "name_en": "(EMPTY)", "action": "none" })
            currentMenuItems = list
        } else if (currentPathZh === "设置") {
            currentMenuItems = [
                { "name_zh": "语言切换", "name_en": "LANGUAGE", "action": "lang" },
                { "name_zh": "字体设置", "name_en": "FONT SETTINGS", "action": "font_menu" },
                { "name_zh": "自动保存", "name_en": "AUTO SAVE", "action": "autosave_menu" },
                { "name_zh": "显示设置", "name_en": "DISPLAY", "action": "display_menu" },
                { "name_zh": "使用教程", "name_en": "TUTORIAL", "action": "show_tutorial" },
                { "name_zh": "返回", "name_en": "BACK", "action": "back" }
            ]
        } else if (currentPathZh === "字体设置") {
            currentMenuItems = [
                { "name_zh": "UI字体", "name_en": "UI FONT", "action": "font_ui" },
                { "name_zh": "编辑器中文字体", "name_en": "EDITOR ZH", "action": "font_zh" },
                { "name_zh": "编辑器英文字体", "name_en": "EDITOR EN", "action": "font_en" },
                { "name_zh": "返回", "name_en": "BACK", "action": "back" }
            ]
        } else if (currentPathZh === "自动保存设置") {
            currentMenuItems = [
                { "name_zh": (autoSaveMode === "blur" ? "* " : "  ") + "失去焦点时", "name_en": (autoSaveMode === "blur" ? "* " : "  ") + "On Blur", "action": "auto_blur" },
                { "name_zh": (autoSaveMode === "close" ? "* " : "  ") + "关闭时", "name_en": (autoSaveMode === "close" ? "* " : "  ") + "On Close", "action": "auto_close" },
                { "name_zh": (autoSaveMode === "char" ? "* " : "  ") + "超[" + autoSaveCharLimit + "]字", "name_en": (autoSaveMode === "char" ? "* " : "  ") + "After [" + autoSaveCharLimit + "]", "action": "auto_char" },
                { "name_zh": (autoSaveMode === "none" ? "* " : "  ") + "从不", "name_en": (autoSaveMode === "none" ? "* " : "  ") + "Never", "action": "auto_none" },
                { "name_zh": "返回", "name_en": "BACK", "action": "back" }
            ]
        } else if (currentPathZh === "显示设置") {
            currentMenuItems = [
                { "name_zh": (enableScanlines ? "* " : "  ") + "扫描线滤镜", "name_en": (enableScanlines ? "* " : "  ") + "Scanlines", "action": "filter_scanlines" },
                { "name_zh": "返回", "name_en": "BACK", "action": "back" }
            ]
        }
        focusIndex = 0
    }

    function enterCurrentItem(item) {
        if (!item || item.action === "none") return
        if (item.action === "lang") { isZh = !isZh; saveConfig(); return }
        if (item.action === "back") { 
            if (currentPathZh === "字体设置" || currentPathZh === "自动保存设置" || currentPathZh === "显示设置") {
                currentPathZh = "设置"
                currentPathEn = "SETTINGS"
            } else {
                currentPathZh = "主界面"
                currentPathEn = "ROOT"
            }
            refreshMenu()
            return 
        }
        if (item.action === "show_tutorial") { showTutorial = true; return }
        if (item.action === "quit") { Qt.quit(); return }
        
        if (item.action === "font_menu") { 
            currentPathZh = "字体设置"
            currentPathEn = "FONT SETTINGS"
            refreshMenu(); return 
        }
        if (item.action === "font_ui" || item.action === "font_zh" || item.action === "font_en") {
            fontEditingAction = item.action.replace("font_", "")
            isFontEditingMode = true
            return 
        }
        
        if (item.action === "autosave_menu") { 
            currentPathZh = "自动保存设置"
            currentPathEn = "AUTO SAVE"
            refreshMenu(); return 
        }
        if (item.action === "auto_blur") { autoSaveMode = "blur"; saveConfig(); refreshMenu(); return }
        if (item.action === "auto_close") { autoSaveMode = "close"; saveConfig(); refreshMenu(); return }
        if (item.action === "auto_char") { 
            autoSaveMode = "char"
            autoSaveCharLimit = 50
            saveConfig()
            refreshMenu()
            return 
        }
        if (item.action === "auto_none") { autoSaveMode = "none"; saveConfig(); refreshMenu(); return }

        if (item.action === "display_menu") { 
            currentPathZh = "显示设置"
            currentPathEn = "DISPLAY"
            refreshMenu(); return 
        }
        if (item.action === "filter_scanlines") { enableScanlines = !enableScanlines; saveConfig(); refreshMenu(); return }

        if (item.action === "new") {
            tempNewFileName = noteManager.generateNewFileName()
            let nextNum = openedNotes.length + 1
            currentNoteTitle = (isZh ? "新便签_" : "Note_") + nextNum
            isNamingMode = true
            return
        }
        if (item.action === "open") { 
            currentPathZh = "管理便签"
            currentPathEn = "MANAGE"
            refreshMenu(); return 
        }
        if (item.action === "settings") { 
            currentPathZh = "设置"
            currentPathEn = "SETTINGS"
            refreshMenu(); return 
        }
        
        if (item.action === "file") {
            let displayName = item.fileName.replace(".txt", "")
            openNote(item.fileName, displayName)
        }
    }

    function openNote(fileName, displayName) {
        let existingIdx = -1
        for (let i = 0; i < openedNotes.length; i++) {
            if (openedNotes[i].fileName === fileName) { existingIdx = i; break }
        }
        if (existingIdx === -1) {
            let newArr = openedNotes.slice()
            newArr.push({ "fileName": fileName, "name_zh": displayName, "name_en": displayName, "cachedText": "" })
            openedNotes = newArr
            currentTabIndex = newArr.length - 1
        } else { currentTabIndex = existingIdx }
        currentFileName = fileName
        currentNoteTitle = displayName
        currentNoteText = noteManager.readNote(fileName)
        savedNoteText = currentNoteText
        charsSinceLastSave = 0
        isEditing = true
        isNamingMode = false
        currentPathZh = "主界面"
        currentPathEn = "ROOT"
        refreshMenu()
    }

    function switchToTab(index) {
        if (index < 0 || index >= openedNotes.length) return
        currentTabIndex = index
        currentFileName = openedNotes[index].fileName
        currentNoteTitle = isZh ? openedNotes[index].name_zh : openedNotes[index].name_en
        currentNoteText = noteManager.readNote(currentFileName)
        savedNoteText = currentNoteText
        charsSinceLastSave = 0
        isEditing = true
        isBackgroundMode = false
    }

    function requestCloseNote(fileName) {
        let idx = -1
        for (let i = 0; i < openedNotes.length; i++) {
            if (openedNotes[i].fileName === fileName) { idx = i; break }
        }
        if (idx === -1) return
        
        if (currentTabIndex === idx && hasUnsavedChanges && autoSaveMode !== "close") {
            closeTargetFileName = fileName
            isCloseConfirm = true
        } else if (autoSaveMode === "close") {
            saveCurrentNote()
            forceCloseNote(fileName)
        } else {
            forceCloseNote(fileName)
        }
    }

    function forceCloseNote(fileName) {
        for (let i = 0; i < openedNotes.length; i++) {
            if (openedNotes[i].fileName === fileName) {
                let newArr = openedNotes.slice()
                newArr.splice(i, 1)
                openedNotes = newArr
                if (currentTabIndex === i) { 
                    isEditing = false
                    currentPathZh = "主界面"
                    currentPathEn = "ROOT"
                    refreshMenu() 
                }
                else if (currentTabIndex > i) currentTabIndex--
                break
            }
        }
    }

    function exitEditing() {
        if (autoSaveMode === "blur") {
            saveCurrentNote()
        }
        
        if (currentTabIndex >= 0 && currentTabIndex < openedNotes.length) {
            let newArr = openedNotes.slice()
            newArr[currentTabIndex].cachedText = currentNoteText
            openedNotes = newArr
        }
        isEditing = false
        currentPathZh = "主界面"
        currentPathEn = "ROOT"
        refreshMenu()
        globalKeyHandler.forceActiveFocus()
    }

    function saveCurrentNote() {
        if (currentFileName !== "") {
            noteManager.saveNote(currentFileName, currentNoteText)
            savedNoteText = currentNoteText 
            charsSinceLastSave = 0
        }
    }

    function saveConfig() {
        let config = "lang=" + (isZh ? "zh" : "en") + "\n"
        config += "ui_font=" + uiFont + "\n"
        config += "editor_zh=" + editorZhFont + "\n"
        config += "editor_en=" + editorEnFont + "\n"
        config += "auto_save_mode=" + autoSaveMode + "\n"
        config += "auto_save_char=" + autoSaveCharLimit + "\n"
        config += "enable_scanlines=" + (enableScanlines ? "1" : "0") + "\n"
        config += "tutorial_seen=" + (showTutorial ? "0" : "1") + "\n"
        noteManager.saveNote("config.ini", config)
    }

    Component.onCompleted: {
        let config = noteManager.readNote("config.ini")
        if (config) {
            let lines = config.split("\n")
            for (let i = 0; i < lines.length; i++) {
                if (lines[i].startsWith("lang=")) isZh = lines[i].split("=")[1] === "zh"
                else if (lines[i].startsWith("ui_font=")) uiFont = lines[i].substring(8)
                else if (lines[i].startsWith("editor_zh=")) editorZhFont = lines[i].substring(10)
                else if (lines[i].startsWith("editor_en=")) editorEnFont = lines[i].substring(10)
                else if (lines[i].startsWith("auto_save_mode=")) autoSaveMode = lines[i].substring(15)
                else if (lines[i].startsWith("auto_save_char=")) autoSaveCharLimit = parseInt(lines[i].substring(15))
                else if (lines[i].startsWith("enable_scanlines=")) enableScanlines = lines[i].split("=")[1] === "1"
                else if (lines[i].startsWith("tutorial_seen=")) showTutorial = lines[i].split("=")[1] === "0"
            }
        } else {
            showTutorial = true
            saveConfig()
        }
        refreshMenu()
        globalKeyHandler.forceActiveFocus()
    }
}