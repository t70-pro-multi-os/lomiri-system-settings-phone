/*
 * This file is part of system-settings
 *
 * Copyright (C) 2015 Canonical Ltd.
 *
 * Contact: Ken VanDine <ken.vandine@canonical.com>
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

#include "phone-plugin.h"

#include <QDebug>
#include <QDBusInterface>
#include <QDBusPendingReply>
#include <QProcessEnvironment>
#include <QtDBus>
#include <LomiriSystemSettings/ItemBase>

using namespace LomiriSystemSettings;

class PhoneItem: public ItemBase
{
    Q_OBJECT

public:
    explicit PhoneItem(const QVariantMap &staticData, QObject *parent = 0);
    void setVisibility(bool visible);
};


PhoneItem::PhoneItem(const QVariantMap &staticData, QObject *parent):
    ItemBase(staticData, parent)
{
    QProcessEnvironment env = QProcessEnvironment::systemEnvironment();
    if (env.contains(QLatin1String("LSS_SHOW_ALL_UI"))) {
        QString showAllS = env.value("LSS_SHOW_ALL_UI", QString());

        if(!showAllS.isEmpty()) {
            setVisibility(true);
            return;
        }
    }

    // Calls are a section of the Cellular page (CallsSection.qml), for each
    // SIM, as Android has them; the Phone page stays for links to it
    // (settings:///system/phone) but is not in the list.
    setVisibility(false);
}

void PhoneItem::setVisibility(bool visible)
{
    setVisible(visible);
}

ItemBase *PhonePlugin::createItem(const QVariantMap &staticData,
                                 QObject *parent)
{
    return new PhoneItem(staticData, parent);
}

#include "phone-plugin.moc"
