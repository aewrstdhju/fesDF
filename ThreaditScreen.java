package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Форум: гайды игроков, голосования сообщества. */
public class ThreaditScreen extends ListFeedAppScreen {

    public ThreaditScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Гайды и голосования";
    }

    @Override
    protected String entryPrefix() {
        return "🗒";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Гайд: 'Полное прохождение данжа за 20 минут'",
                "Голосование: что строить дальше на спавне?",
                "Тред: лучшие комбинации зачарований",
                "AMA с лидером топ-клана сервера"
        };
    }
}
