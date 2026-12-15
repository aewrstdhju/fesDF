package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Одноразовые подсказки к тайникам (исчезают после прочтения). */
public class SnapGhostScreen extends ListFeedAppScreen {

    public SnapGhostScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Исчезающие подсказки к тайникам";
    }

    @Override
    protected String entryPrefix() {
        return "👻";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Тайник у старого дуба — просмотр исчезнет через 10 сек",
                "Клад в заброшенной шахте, сектор 7",
                "Сундук под водопадом на севере",
                "Секретный проход за водопадом"
        };
    }
}
