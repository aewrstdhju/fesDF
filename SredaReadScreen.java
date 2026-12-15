package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Длинные гайды и лор-статьи от NPC-авторов. */
public class SredaReadScreen extends ListFeedAppScreen {

    public SredaReadScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Гайды и лор-статьи";
    }

    @Override
    protected String entryPrefix() {
        return "📖";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "'История древних цивилизаций пустыни' — 12 мин",
                "'Полный гайд по зачарованиям' — 8 мин",
                "'Как выжить в первую ночь: взгляд ветерана' — 5 мин",
                "'Забытые руины: что они скрывают' — 15 мин"
        };
    }
}
