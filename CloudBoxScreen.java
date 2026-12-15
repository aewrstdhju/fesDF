package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Облачное хранилище: бэкап инвентаря и координат. */
public class CloudBoxScreen extends ListFeedAppScreen {

    public CloudBoxScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Бэкапы инвентаря и координат";
    }

    @Override
    protected String entryPrefix() {
        return "☁";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Бэкап инвентаря — вчера, 21:14",
                "Координаты базы 'Шахта' сохранены",
                "Координаты базы 'Ферма' сохранены",
                "Восстановить последний бэкап"
        };
    }
}
