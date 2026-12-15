package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Сериалы-лорбук: подсказки к сюжетным квестам. */
public class FlickNetScreen extends ListFeedAppScreen {

    public FlickNetScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Сериалы-лорбук";
    }

    @Override
    protected String entryPrefix() {
        return "🎞";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "'Падение Края' — сезон 1, серия 3",
                "'Хроники Нижнего мира' — новая серия",
                "'Последний крафтер' — финал сезона",
                "Документалка: 'Тайны старых шахт'"
        };
    }
}
