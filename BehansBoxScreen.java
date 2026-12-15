package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Портфолио: галерея построек других игроков, заказы на дизайн. */
public class BehansBoxScreen extends ListFeedAppScreen {

    public BehansBoxScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Портфолио построек, заказы на дизайн";
    }

    @Override
    protected String entryPrefix() {
        return "🎨";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Портфолио 'АрхитекторMax' — 18 проектов",
                "Заказ: спроектировать фасад таверны (25 монет)",
                "Конкурс порталов — приём работ до пятницы",
                "Разместить свою постройку в портфолио"
        };
    }
}
