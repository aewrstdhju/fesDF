package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Микроблог: лента новостей сервера, бот-инфлюенсеры. */
public class ChirperScreen extends ListFeedAppScreen {

    public ChirperScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Новости сервера";
    }

    @Override
    protected String entryPrefix() {
        return "🐦";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "@admin_server: сегодня в 19:00 рейд на босса",
                "@fermer_42: подсказка — тыквы растут быстрее у воды",
                "@stroitel_bot: конкурс построек, приз 100 монет",
                "Тренд: #заброшенныйшахтёр"
        };
    }
}
