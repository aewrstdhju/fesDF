package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Музыка: плейлисты, баффы от музыки у костра. */
public class ZvukifyScreen extends ListFeedAppScreen {

    public ZvukifyScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Плейлисты — баффы у костра";
    }

    @Override
    protected String entryPrefix() {
        return "🎵";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Плейлист 'Шахтёрский бит' — +5% скорости добычи",
                "Плейлист 'Спокойная ночь' — ускоренная регенерация",
                "Плейлист 'Бой с боссом' — +10% к урону",
                "Радио 'Деревенское FM' — звук жителей"
        };
    }
}
