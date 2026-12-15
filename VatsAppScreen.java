package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Мессенджер: переписка с торговцами, групповые чаты кланов. */
public class VatsAppScreen extends ListFeedAppScreen {

    public VatsAppScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Торговцы и групповые чаты";
    }

    @Override
    protected String entryPrefix() {
        return "💬";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Группа 'Союзники' — 12 сообщений",
                "Торговец Мария: 'Есть алмазы на обмен'",
                "Кузнец Олег: заказ готов",
                "Групповой звонок начался"
        };
    }
}
