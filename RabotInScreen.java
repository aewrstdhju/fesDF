package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Доска вакансий/контрактов на зарплату (SIM-коины). */
public class RabotInScreen extends ListFeedAppScreen {

    public RabotInScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Контракты на SIM-коины";
    }

    @Override
    protected String entryPrefix() {
        return "💼";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Контракт: построить мост (20 монет)",
                "Контракт: добыть 64 железа (15 монет)",
                "Контракт: расчистить территорию (10 монет)",
                "Вакансия: охранник каравана (30 монет)"
        };
    }
}
