// main.qml
import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQml.Models

Window {
    id: mainWindow
    visible: true
    title: "Cinema Database Viewer"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // Заголовок
        Text {
            Layout.fillWidth: true
            text: "Cinema Management System"
        }

        // Кнопки для открытия таблиц
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Layout.alignment: Qt.AlignHCenter

            Button {
                text: "Films"
                width: 120
                height: 40
                contentItem: Text {
                    text: parent.text
                }
                onClicked: filmsWindow.show()
            }
            Button {
                text: "Tickets reserve"
                width: 120
                height: 40
                contentItem: Text {
                    text: parent.text
                }
                onClicked: reserveTicketWindow.show()
            }

            Button {
                text: "Tickets refunding"
                width: 120
                height: 40
                contentItem: Text {
                    text: parent.text
                }
                onClicked: refundTicketWindow.show()
            }


            Button {
                text: "Tickets"
                width: 120
                height: 40
                contentItem: Text {
                    text: parent.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: ticketsWindow.show()
            }

            // Button {
            //     text: "Discounts"
            //     width: 120
            //     height: 40
            //     font.pixelSize: 14
            //     background: Rectangle {
            //         color: parent.hovered ? "#d13438" : "#cc0000"
            //         radius: 5
            //     }
            //     contentItem: Text {
            //         text: parent.text
            //         color: "white"
            //         horizontalAlignment: Text.AlignHCenter
            //         verticalAlignment: Text.AlignVCenter
            //         font: parent.font
            //     }
            //     onClicked: discountsWindow.show()
            // }

            // Button {
            //     text: "Halls"
            //     width: 120
            //     height: 40
            //     font.pixelSize: 14
            //     background: Rectangle {
            //         color: parent.hovered ? "#7f7f00" : "#666600"
            //         radius: 5
            //     }
            //     contentItem: Text {
            //         text: parent.text
            //         color: "white"
            //         horizontalAlignment: Text.AlignHCenter
            //         verticalAlignment: Text.AlignVCenter
            //         font: parent.font
            //     }
            //     onClicked: hallsWindow.show()
            // }
        }

        // // Информационная панель
        // Rectangle {
        //     Layout.fillWidth: true
        //     Layout.fillHeight: true
        //     border.width: 1

        //     ColumnLayout {
        //         anchors.fill: parent
        //         anchors.margins: 20
        //         spacing: 10

        //         Text {
        //             text: "Database Information"
        //             font.pixelSize: 18
        //             font.bold: true
        //             color: "#333333"
        //         }

        //         Text {
        //             text: "• Films: Информация о фильмах (название, возрастное ограничение, формат)"
        //             Layout.fillWidth: true
        //         }

        //         Text {
        //             text: "• Screenings: Расписание сеансов (дата/время, зал, фильм, цена)"
        //             Layout.fillWidth: true
        //         }

        //         Text {
        //             text: "• Discounts: Доступные скидки (название, процент, условия)"
        //             Layout.fillWidth: true
        //         }

        //         Text {
        //             text: "• Halls: Информация о залах (название, адрес, техническое оснащение)"
        //             Layout.fillWidth: true
        //         }

        //         Item { Layout.fillHeight: true }
        //     }
        // }
    }

    // ===== ОКНО FILMS =====
    Window {
        id: filmsWindow
        width: 700
        height: 500
        title: "Films"
        modality: Qt.ApplicationModal

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10

            Text {
                text: "Films Database"
                font.pixelSize: 18
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
            }

            TableView {
                id: filmsTable
                Layout.fillWidth: true
                Layout.fillHeight: true
                columnSpacing: 1
                rowSpacing: 1
                clip: true

                model: dbManager.getFilmsModel()

                delegate: Rectangle {
                    color: row % 2 === 0 ? "#ffffff" : "#f5f5f5"
                    border.color: "#e0e0e0"
                    implicitWidth: text.implicitWidth + 20
                    implicitHeight: 30

                    Text {
                        id: text
                        text: display
                        padding: 5
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 11
                    }
                }
            }

            Button {
                text: "Close"
                Layout.alignment: Qt.AlignRight
                onClicked: filmsWindow.close()
            }
        }
    }

    Window{
        id: reserveTicketWindow
        title: "Ticket reservation"
        modality: Qt.ApplicationModal
        ColumnLayout{
            Row {
                spacing: 5
                Repeater{
                    id: ticketFields
                    model: ["Number", "Series", "Fiscal document number", "Screening datetime\nгггг-мм-дд чч:мм:сс", "Hall ID", "Row", "Seat", "Used pushkin card\nyes/no"]
                    delegate: Column{
                        property string txt: ticketPropertyInput.text
                        Text{
                            text: modelData
                        }
                        TextEdit{
                            id: ticketPropertyInput
                            objectName: "input_" + index
                            width: 90
                            height: 36
                        }
                    }
                }
            }
            Row{
                Button{
                    text: "reserve"
                    onClicked: {
                        var args = [];
                        for (var i = 0; i < ticketFields.count; ++i) {
                            var item = ticketFields.itemAt(i);
                            args.push(item.txt);
                            console.log(item.txt);
                        }
                        if (dbManager.tryReserveTicket_str(...args)) reserveOk.open();
                        else reserveFail.open();
                    }
                    Dialog{
                        id: reserveOk
                        contentItem: Text {
                            text: "Ticket reserved"
                        }
                        standardButtons: Dialog.Ok
                    }
                    Dialog{
                        id: reserveFail
                        contentItem: Text {
                            text: "Ticket reservation failed"
                        }
                        standardButtons: Dialog.Ok
                    }
                }
                Button {
                    text: "Close"
                    onClicked: reserveTicketWindow.close()
                }
            }
        }
    }

    Window{
        id: refundTicketWindow
        title: "Ticket refunding"
        modality: Qt.ApplicationModal
        ColumnLayout{
            Row {
                spacing: 5
                Repeater{
                    id: ticketNS
                    model: ["Number", "Series"]
                    delegate: Column{
                        property string txt: ns.text
                        Text{
                            text: modelData
                        }
                        TextEdit{
                            id: ns
                            objectName: "input_" + index
                            width: 90
                            height: 36
                        }
                    }
                }
            }
            Row{
                Button{
                    text: "refund"
                    onClicked: {
                        var args = [];
                        for (var i = 0; i < ticketNS.count; ++i) {
                            var item = ticketNS.itemAt(i);
                            args.push(item.txt);
                            console.log(item.txt);
                        }
                        if (dbManager.tryRefundTicket(...args)) refundOk.open();
                        else refundFail.open();
                    }
                    Dialog{
                        id: refundOk
                        contentItem: Text {
                            text: "Ticket refunded"
                        }
                        standardButtons: Dialog.Ok
                    }
                    Dialog{
                        id: refundFail
                        contentItem: Text {
                            text: "Ticket refunding failed"
                        }
                        standardButtons: Dialog.Ok
                    }
                }
                Button {
                    text: "Close"
                    onClicked: refundTicketWindow.close()
                }
            }
        }
    }

    Window {
        id: ticketsWindow
        width: 800
        height: 500
        title: "Tickets"
        modality: Qt.ApplicationModal

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10

            Text {
                text: "Tickets table"
                Layout.alignment: Qt.AlignHCenter
            }

            TableView {
                id: ticketsTable
                Layout.fillWidth: true
                Layout.fillHeight: true
                columnSpacing: 1
                rowSpacing: 1
                clip: true

                model: dbManager.getTicketsModel()

                selectionModel: ItemSelectionModel {
                    model: ticketsTable.model
                }
                // selectionBehavior: TableView.SelectCells

                delegate: Rectangle {
                    // required property bool selected
                    required property bool current
                    property string txt: ticketField.text
                    color: row == ticketsTable.currentRow ?"blue" : "lightgray"
                    border.color: "#e0e0e0"
                    implicitWidth: ticketField.implicitWidth + 20
                    implicitHeight: 30

                    TextEdit {
                        id: ticketField
                        text: display
                        padding: 5
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 11
                        readOnly: column < 2
                        enabled: column >= 2
                    }
                }
            }

            Row{
                Button{
                    text:"REMOVE TICKET"
                    Layout.alignment: Qt.AlignLeft
                    onClicked: {
                        if (dbManager.tryRemoveTicket(ticketsTable.model.data(ticketsTable.model.index(ticketsTable.currentRow, 0)), ticketsTable.model.data(ticketsTable.model.index(ticketsTable.currentRow, 1)))) {
                            rezDialog.text = "Remove succes";
                        }
                        else {
                            rezDialog.text = "Remove fail";
                        }
                        rezDialog.open();
                    }
                }

                // Button{
                //     text:"UPDATE TICKET"
                //     Layout.alignment: Qt.AlignLeft
                //     onClicked: {
                //         var args = [];
                //         for (var i = 0; i < ticketsTable.model.columnCount(); ++i) {
                //             args.push(ticketsTable.model.data(ticketsTable.model.index(ticketsTable.currentRow, i)));
                //         }
                //         console.log(...args);
                //         if (dbManager.tryUpdateTicket_str(...args)) {
                //             rezDialog.text = "Update succes";
                //         }
                //         else {
                //             rezDialog.text = "Update fail";
                //         }
                //         rezDialog.open();
                //     }
                // }

                Button{
                    text:"update table"
                    onClicked: dbManager.updateModel(ticketsTable.model)
                }

                Button {
                    text: "Close"
                    Layout.alignment: Qt.AlignRight
                    onClicked: ticketsWindow.close()
                }
            }
            Dialog{
                id: rezDialog
                property string text: ""
                contentItem: Text {
                    text: rezDialog.text
                    height: 20
                }
                standardButtons: Dialog.Ok
            }
        }
    }

    // // ===== ОКНО DISCOUNTS =====
    // Window {
    //     id: discountsWindow
    //     width: 600
    //     height: 400
    //     title: "Discounts"
    //     modality: Qt.ApplicationModal

    //     ColumnLayout {
    //         anchors.fill: parent
    //         anchors.margins: 10
    //         spacing: 10

    //         Text {
    //             text: "Discounts Database"
    //             font.pixelSize: 18
    //             font.bold: true
    //             Layout.alignment: Qt.AlignHCenter
    //         }

    //         TableView {
    //             id: discountsTable
    //             Layout.fillWidth: true
    //             Layout.fillHeight: true
    //             columnSpacing: 1
    //             rowSpacing: 1
    //             clip: true

    //             model: dbManager.getDiscountsModel()

    //             delegate: Rectangle {
    //                 color: row % 2 === 0 ? "#ffffff" : "#f5f5f5"
    //                 border.color: "#e0e0e0"
    //                 implicitWidth: text.implicitWidth + 20
    //                 implicitHeight: 30

    //                 Text {
    //                     id: text
    //                     text: display
    //                     padding: 5
    //                     verticalAlignment: Text.AlignVCenter
    //                     font.pixelSize: 11
    //                 }
    //             }
    //         }

    //         Button {
    //             text: "Close"
    //             Layout.alignment: Qt.AlignRight
    //             onClicked: discountsWindow.close()
    //         }
    //     }
    // }

    // // ===== ОКНО HALLS =====
    // Window {
    //     id: hallsWindow
    //     width: 700
    //     height: 400
    //     title: "Halls"
    //     modality: Qt.ApplicationModal

    //     ColumnLayout {
    //         anchors.fill: parent
    //         anchors.margins: 10
    //         spacing: 10

    //         Text {
    //             text: "Halls Database"
    //             font.pixelSize: 18
    //             font.bold: true
    //             Layout.alignment: Qt.AlignHCenter
    //         }

    //         TableView {
    //             id: hallsTable
    //             Layout.fillWidth: true
    //             Layout.fillHeight: true
    //             columnSpacing: 1
    //             rowSpacing: 1
    //             clip: true

    //             model: dbManager.getHallsModel()

    //             delegate: Rectangle {
    //                 color: row % 2 === 0 ? "#ffffff" : "#f5f5f5"
    //                 border.color: "#e0e0e0"
    //                 implicitWidth: text.implicitWidth + 20
    //                 implicitHeight: 30

    //                 Text {
    //                     id: text
    //                     text: display
    //                     padding: 5
    //                     verticalAlignment: Text.AlignVCenter
    //                     font.pixelSize: 11
    //                 }
    //             }
    //         }

    //         Button {
    //             text: "Close"
    //             Layout.alignment: Qt.AlignRight
    //             onClicked: hallsWindow.close()
    //         }
    //     }
    // }
}
