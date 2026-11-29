/*
 * This file is part of system-settings
 *
 * Copyright (C) 2026 lexia lim
 *
 * This program is free software: you can redistribute it and/or modify it
 * under the terms of the GNU General Public License version 3, as published
 * by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranties of
 * MERCHANTABILITY, SATISFACTORY QUALITY, or FITNESS FOR A PARTICULAR
 * PURPOSE.  See the GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

// Calls, a section of the Cellular page for each SIM (call waiting, call
// forwarding, the carrier's services), as Android has them with the SIM's
// network settings; the Phone page is no longer in the list. Dialpad tones
// are on the Sound page.
import QtQuick 2.4
import GSettings 1.0
import SystemSettings 1.0
import Lomiri.Components 1.3
import Lomiri.Components.ListItems 1.3 as ListItem
import QOfono 0.2
import "i18nd.js" as I18nd

Column {
    id: calls
    objectName: "callsSection"

    // The page the call pages open next to.
    property Item page
    property var sims: []
    readonly property int presentCount: {
        var n = 0;
        sims.forEach(function (sim) { if (sim.present) n++; });
        return n;
    }

    function rebuild(modems) {
        sims.forEach(function (sim) { sim.destroy(); });
        var component = Qt.createComponent("Ofono.qml");
        var list = [];
        modems.forEach(function (path) {
            var sim = component.createObject(calls, { path: path });
            if (sim === null)
                console.warn("Failed to create Ofono qml:", component.errorString());
            else
                list.push(sim);
        });
        sims = list;
    }

    function simName(sim, index) {
        var names = phoneSettings.simNames;
        return (names && names[sim.path]) ? names[sim.path] : "SIM %1".arg(index + 1);
    }

    function hasServices(sim) {
        var map = sim.simMng.serviceNumbers;
        for (var num in map) {
            if (map.hasOwnProperty(num))
                return sim.simMng.present;
        }
        return false;
    }

    OfonoManager {
        onModemsChanged: calls.rebuild(modems.slice(0).sort())
    }

    GSettings {
        id: phoneSettings
        schema.id: "com.lomiri.phone"
    }

    SettingsItemTitle {
        visible: calls.presentCount > 0
        text: I18nd.tr("Calls")
    }

    Repeater {
        model: calls.sims

        delegate: Column {
            readonly property var sim: modelData
            readonly property string name: calls.simName(sim, index)
            readonly property bool several: calls.presentCount > 1

            anchors { left: parent.left; right: parent.right }
            visible: sim.present

            ListItem.Standard {
                visible: several
                text: name
                highlightWhenPressed: false
                showDivider: false
            }

            ListItem.Standard {
                objectName: "callWaitSim" + index
                text: I18nd.tr("Call waiting")
                progression: true
                onClicked: pageStack.addPageToNextColumn(calls.page,
                    Qt.resolvedUrl("CallWaiting.qml"),
                    several ? { sim: sim, headerTitle: name } : { sim: sim })
            }

            ListItem.SingleValue {
                objectName: "callFwdSim" + index
                text: I18nd.tr("Call forwarding")
                progression: true
                value: sim.getCallForwardingSummary()
                onClicked: pageStack.addPageToNextColumn(calls.page,
                    Qt.resolvedUrl("CallForwarding.qml"),
                    several ? { sim: sim, headerTitle: name } : { sim: sim })
            }

            ListItem.Standard {
                objectName: "simServicesSim" + index
                // TRANSLATORS: %1 is the name of the (network) carrier
                text: I18nd.tr("%1 Services").arg(sim.netReg.name ? sim.netReg.name : I18nd.tr("SIM"))
                progression: true
                enabled: calls.hasServices(sim)
                showDivider: false
                onClicked: pageStack.addPageToNextColumn(calls.page,
                    Qt.resolvedUrl("Services.qml"), {
                        carrierString: sim.netReg.name ? sim.netReg.name : I18nd.tr("SIM"),
                        sim: sim.simMng
                    })
            }

            ListItem.Divider {}
        }
    }
}
