package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Доски идей: схемы построек и рецептов. */
public class PinBoardScreen extends ListFeedAppScreen {

    public PinBoardScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Схемы построек и рецептов";
    }

    @Override
    protected String entryPrefix() {
        return "📌";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Доска 'Средневековый замок'",
                "Доска 'Компактные фермы'",
                "Доска 'Редстоун-механизмы'",
                "Сохранённая схема: автоматическая сортировка"
        };
    }
}
