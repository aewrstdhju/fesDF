package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Свободное приложение: открытые редстоун-чертежи сообщества. */
public class HubGitScreen extends ListFeedAppScreen {

    public HubGitScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Открытые чертежи (всегда доступно)";
    }

    @Override
    protected String entryPrefix() {
        return "⌨";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "redstone/auto-sorter — 340 звёзд",
                "farms/golem-farm-v2 — 212 звёзд",
                "builds/medieval-castle-schematic — 189 звёзд",
                "Опубликовать свою схему"
        };
    }
}
