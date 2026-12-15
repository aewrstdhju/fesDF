package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Фотолента: скриншоты построек, лайки = репутация. */
public class InstaGrustScreen extends ListFeedAppScreen {

    public InstaGrustScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Фото построек, лайки = репутация";
    }

    @Override
    protected String entryPrefix() {
        return "📷";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Ваш замок — 128 лайков",
                "Ферма 'Золотой урожай' — 64 лайка",
                "Подземная база — 302 лайка",
                "Новый пост: ферма зельеварения"
        };
    }
}
