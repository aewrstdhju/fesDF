package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Соцсеть: группы по интересам, барахолка предметов. */
public class FaceBlokScreen extends ListFeedAppScreen {

    public FaceBlokScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Группы и барахолка";
    }

    @Override
    protected String entryPrefix() {
        return "👥";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Группа 'Фермеры сервера' — 230 участников",
                "Барахолка: меняю 10 алмазов на незерит",
                "Группа 'Строители' — обсуждение темы недели",
                "Объявление: продаю зачарованную книгу"
        };
    }
}
