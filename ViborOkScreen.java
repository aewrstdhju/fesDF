package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Мессенджер: голосовые NPC-сообщения, звонки-квесты. */
public class ViborOkScreen extends ListFeedAppScreen {

    public ViborOkScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Голосовые сообщения и звонки-квесты";
    }

    @Override
    protected String entryPrefix() {
        return "🎙";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Голосовое от старосты деревни (0:42)",
                "Пропущенный звонок: Кузнец Олег",
                "Голосовое: координаты засады мобов",
                "Позвонить торговцу-страннику"
        };
    }
}
