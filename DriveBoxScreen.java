package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Общий доступ к картам баз союзников. */
public class DriveBoxScreen extends ListFeedAppScreen {

    public DriveBoxScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Общие карты баз союзников";
    }

    @Override
    protected String entryPrefix() {
        return "🗂";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Карта базы клана 'Северный форпост'",
                "Карта общего склада ресурсов",
                "План подземного метро между базами",
                "Загрузить новую карту"
        };
    }
}
