package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Видео-лента: туториалы и лор-ролики, дают подсказки по крафту/квестам. */
public class MuTubeScreen extends ListFeedAppScreen {

    public MuTubeScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Видео и туториалы";
    }

    @Override
    protected String entryPrefix() {
        return "▶";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Как построить ферму голема за 10 минут",
                "ТОП-5 схем редстоуна для новичков",
                "Разбор нового обновления сервера",
                "Прохождение данжа 'Заброшенный шахтёр'"
        };
    }
}
