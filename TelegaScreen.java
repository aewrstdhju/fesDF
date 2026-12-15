package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Мессенджер: чат с NPC и каналы с квестами. */
public class TelegaScreen extends ListFeedAppScreen {

    public TelegaScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Чаты и каналы с квестами";
    }

    @Override
    protected String entryPrefix() {
        return "✉";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Канал 'Новости сервера' — 3 непрочитанных",
                "Торговец Фёдор: 'Нужна помощь с грузом'",
                "Клан 'Северный форпост' — сбор в 20:00",
                "Бот-помощник: подсказка к текущему квесту"
        };
    }
}
