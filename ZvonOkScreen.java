package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Свободное приложение: созвоны-контракты с NPC-работодателями. */
public class ZvonOkScreen extends ListFeedAppScreen {

    public ZvonOkScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Видеозвонки с работодателями (всегда доступно)";
    }

    @Override
    protected String entryPrefix() {
        return "📹";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Созвон: собеседование на контракт 'Строитель'",
                "Созвон: инструктаж по добыче на шахте",
                "Запланированный звонок с главой гильдии",
                "Групповой созвон клана — через 10 мин"
        };
    }
}
