package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Зашифрованные подсказки тайных обществ — нужно "расшифровать" текст. */
public class SigNullScreen extends ListFeedAppScreen {

    public SigNullScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Зашифрованные сообщения тайного общества";
    }

    @Override
    protected String entryPrefix() {
        return "🔐";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "⣏⠃⠗⠁⠞⠀ ⠺⠁⠊⠞⠎ ⠁⠞ ⠍⠊⠙⠝⠊⠛⠓⠞ (нажмите, чтобы расшифровать)",
                "Пароль дня: 'изумрудный закат'",
                "Встреча общества — заброшенная башня, полночь",
                "Новый участник одобрен: @strannik99"
        };
    }
}
