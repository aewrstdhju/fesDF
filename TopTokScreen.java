package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Короткие видео с мини-испытаниями на награду. */
public class TopTokScreen extends ListFeedAppScreen {

    public TopTokScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Испытания на скорость и награду";
    }

    @Override
    protected String entryPrefix() {
        return "🎬";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Испытание: сруби дерево за 15 сек",
                "Испытание: паркур через 10 блоков лавы",
                "Испытание: найди 5 алмазов за 3 минуты",
                "Тренд недели: 'Самый странный дом'"
        };
    }
}
